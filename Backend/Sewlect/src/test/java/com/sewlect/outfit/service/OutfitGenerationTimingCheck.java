package com.sewlect.outfit.service;

import com.sewlect.catalog.domain.SlotQuery;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.catalog.repository.ProductSlotQueryRepository;
import com.sewlect.catalog.service.ProductSearchService;
import com.sewlect.catalog.service.ProductStyleTagQueryService;
import com.sewlect.common.config.CommonBeansConfig;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.feed.domain.FeedRefill;
import com.sewlect.feed.service.FeedEntryPersistenceService;
import com.sewlect.feed.service.FeedHistoryService;
import com.sewlect.feed.service.FeedRankingService;
import com.sewlect.feed.service.FeedRefillComposer;
import com.sewlect.feed.service.PopularFeedService;
import com.sewlect.feed.support.FeedMix;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.enums.Sex;
import com.sewlect.identity.service.UserProfileQueryService;
import com.sewlect.identity.service.UserStylePreferenceQueryService;
import com.sewlect.outfit.domain.FeedBatch;
import com.sewlect.outfit.domain.OutfitBlueprint;
import com.sewlect.outfit.domain.SlotDescription;
import com.sewlect.outfit.engine.AssemblyRequest;
import com.sewlect.outfit.engine.CompatibleSlotSearch;
import com.sewlect.outfit.engine.FeedAssembly;
import com.sewlect.outfit.engine.FeedHistory;
import com.sewlect.outfit.engine.OutfitAssemblyEngine;
import com.sewlect.outfit.engine.PlannedSlot;
import com.sewlect.outfit.engine.SeasonBias;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.rules.OutfitRules;
import com.sewlect.outfit.support.BudgetCeilingResolver;
import com.sewlect.outfit.support.OutfitGenderFilterResolver;
import com.sewlect.outfit.support.OutfitItemAssembler;
import com.sewlect.outfit.support.OutfitItemSetHasher;
import com.sewlect.outfit.support.OutfitShapeValidator;
import com.sewlect.social.service.OutfitPopularityService;
import com.sewlect.social.service.PopularOutfitQueryService;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import com.sewlect.support.EngineCatalogSeed;
import com.sewlect.support.MixedFeedSeed;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfSystemProperty;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.context.annotation.Import;
import org.springframework.data.domain.Vector;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import java.io.IOException;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.Set;
import java.util.UUID;
import java.util.function.IntSupplier;
import java.util.stream.IntStream;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

@DataJpaTest
@Transactional(propagation = Propagation.NOT_SUPPORTED)
@EnabledIfSystemProperty(named = "sewlect.timing", matches = "true")
@Import({JpaAuditingConfig.class, CommonBeansConfig.class, ProductSlotQueryRepository.class, ProductSearchService.class,
        CompatibleSlotSearch.class, OutfitRules.class, OutfitCompatibilityScorer.class, OutfitItemSetHasher.class,
        OutfitAssemblyEngine.class, SeasonBias.class, FeedHistoryService.class, ProductStyleTagQueryService.class,
        UserStylePreferenceQueryService.class, OutfitBatchPersistenceService.class, OutfitPersistenceService.class,
        OutfitInsertService.class, OutfitItemAssembler.class, OutfitGenderFilterResolver.class,
        BudgetCeilingResolver.class, OutfitCandidateGenerator.class, PromptOutfitGenerationService.class,
        OutfitDefectService.class, OutfitItemQueryService.class, OutfitShapeValidator.class,
        OutfitPopularityService.class, PopularOutfitQueryService.class, PopularFeedService.class,
        FeedRankingService.class, FeedMix.class, FeedRefillComposer.class, FeedEntryPersistenceService.class})
class OutfitGenerationTimingCheck extends AbstractPostgresIntegrationTest {

    private static final int PER_ROLE = 1_000;
    private static final int RUNS = 5;
    private static final Path RESULT_FILE = Path.of("target", "outfit-generation-timing.txt");
    private static final Set<String> ALL_GENDERS = Set.of("Men", "Women", "Unisex");
    private static final BigDecimal CEILING = new BigDecimal("330");

    @MockitoBean
    private PromptExtractionService promptExtractionService;
    @MockitoBean
    private PromptQueryEmbeddingService promptQueryEmbeddingService;
    @MockitoBean
    private UserProfileQueryService userProfileQueryService;
    @MockitoBean
    private AiPromptQueryService aiPromptQueryService;

    @Autowired
    private OutfitCandidateGenerator generator;

    @Autowired
    private FeedRefillComposer composer;

    @Autowired
    private FeedEntryPersistenceService persistenceService;

    @Autowired
    private OutfitPopularityService popularityService;

    @Autowired
    private PromptOutfitGenerationService promptOutfitGenerationService;

    @Autowired
    private OutfitAssemblyEngine engine;

    @Autowired
    private ProductSearchService productSearchService;

    @Autowired
    private EntityManager entityManager;

    @Autowired
    private PlatformTransactionManager transactionManager;

    @Test
    void timeAFeedRefillAndATwoBlueprintSearch() throws IOException {
        TransactionTemplate transaction = new TransactionTemplate(transactionManager);
        transaction.executeWithoutResult(status -> EngineCatalogSeed.seed(entityManager, PER_ROLE));
        Random random = new Random(3);
        when(promptQueryEmbeddingService.embedAll(any())).thenAnswer(invocation ->
                invocation.<List<String>>getArgument(0).stream().map(description -> Vector.of(unit(random))).toList());
        List<OutfitBlueprint> blueprints = List.of(
                new OutfitBlueprint(List.of(new SlotDescription(GarmentRole.TOP, "a crisp white shirt"),
                        new SlotDescription(GarmentRole.BOTTOM, "dark slim jeans"),
                        new SlotDescription(GarmentRole.FOOTWEAR, "white leather sneakers"))),
                new OutfitBlueprint(List.of(new SlotDescription(GarmentRole.FULL_BODY, "a midi summer dress"),
                        new SlotDescription(GarmentRole.FOOTWEAR, "flat sandals"))));
        try {
            List<String> lines = new ArrayList<>();
            lines.add(measure("feed refill (" + PER_ROLE * 6 + " products, batch 50)",
                    () -> generator.generate(profile(),
                            FeedBatch.forYou(50, Set.of(), List.of(), List.of())).outfits().size()));
            lines.add(measure("two-blueprint search (batch 50)", () -> promptOutfitGenerationService
                    .buildOutfits(blueprints, ALL_GENDERS, CEILING, List.of())
                    .map(List::size).orElse(0)));
            transaction.executeWithoutResult(status -> MixedFeedSeed.tagSeededProducts(entityManager));
            List<UUID> popular = generator.generate(profile(), FeedBatch.forYou(20, Set.of(), List.of(), List.of()))
                    .outfits().stream().map(Outfit::getId).toList();
            transaction.executeWithoutResult(status -> MixedFeedSeed.likeByTwoOthers(entityManager, popular));
            popularityService.refresh();
            lines.add(measure("mixed refill for a new shopper, composed and queued (batch 50)", () -> {
                UUID shopper = transaction.execute(status -> MixedFeedSeed.shopper(entityManager));
                FeedRefill refill = composer.compose(profile(shopper));
                return persistenceService.enqueue(shopper, refill.outfits(), refill.rankScores(), refill.sources());
            }));
            FeedAssembly freshFeed = new FeedAssembly(UUID.randomUUID(), Set.of(), false, Set.of(), FeedHistory.NONE, List.of());
            lines.add(measure("feed assembly only, nothing saved", () -> engine.assemble(
                    AssemblyRequest.forFeed(ALL_GENDERS, CEILING, 50, freshFeed)).outfits().size()));
            List<List<PlannedSlot>> plans = List.of(
                    List.of(new PlannedSlot(GarmentRole.TOP, unit(random)),
                            new PlannedSlot(GarmentRole.BOTTOM, unit(random)),
                            new PlannedSlot(GarmentRole.FOOTWEAR, unit(random))),
                    List.of(new PlannedSlot(GarmentRole.FULL_BODY, unit(random)),
                            new PlannedSlot(GarmentRole.FOOTWEAR, unit(random))));
            lines.add(measure("two-blueprint search assembly only, nothing saved", () -> engine.assemble(
                    AssemblyRequest.forSearch(ALL_GENDERS, CEILING, 50, plans, Set.of())).outfits().size()));
            SlotQuery bottoms = new SlotQuery(GarmentRole.BOTTOM, ALL_GENDERS, CEILING,
                    Map.of(WearAttribute.WARMTH, Set.of("LIGHT", "MEDIUM"), WearAttribute.FORMALITY_LEVEL,
                            Set.of("CASUAL", "SMART")), null, unit(random), Set.of(), 15);
            lines.add(measure("20 slot queries of 15 rows each", () -> IntStream.range(0, 20)
                    .map(index -> productSearchService.findSlotCandidates(bottoms).size()).sum()));
            Files.createDirectories(RESULT_FILE.getParent());
            Files.writeString(RESULT_FILE, String.join(System.lineSeparator(), lines));
        } finally {
            transaction.executeWithoutResult(status -> MixedFeedSeed.clear(entityManager));
            popularityService.refresh();
        }
    }

    private static String measure(String label, IntSupplier run) {
        int warmUpSize = run.getAsInt();
        long[] millis = new long[RUNS];
        int[] sizes = new int[RUNS];
        for (int i = 0; i < RUNS; i++) {
            long start = System.nanoTime();
            sizes[i] = run.getAsInt();
            millis[i] = (System.nanoTime() - start) / 1_000_000;
        }
        long[] sorted = millis.clone();
        Arrays.sort(sorted);
        return label + ": warm-up built " + warmUpSize + "; runs ms " + Arrays.toString(millis) + " (median "
                + sorted[RUNS / 2] + "); outfits per run " + Arrays.toString(sizes);
    }

    private static UserProfile profile() {
        return profile(UUID.randomUUID());
    }

    private static UserProfile profile(UUID userId) {
        return UserProfile.builder().userId(userId).sex(Sex.OTHER)
                .averageBudgetPerOutfit(new BigDecimal("300")).build();
    }

    private static float[] unit(Random random) {
        float[] vector = new float[Product.TEXT_EMBEDDING_DIMENSIONS];
        double length = 0;
        for (int i = 0; i < vector.length; i++) {
            vector[i] = (float) random.nextGaussian();
            length += vector[i] * vector[i];
        }
        for (int i = 0; i < vector.length; i++) {
            vector[i] = (float) (vector[i] / Math.sqrt(length));
        }
        return vector;
    }
}
