package com.sewlect.outfit.service;

import com.sewlect.catalog.service.ProductStyleTagQueryService;
import com.sewlect.common.taxonomy.enums.Warmth;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.enums.Sex;
import com.sewlect.outfit.domain.FeedBatch;
import com.sewlect.outfit.domain.GeneratedOutfits;
import com.sewlect.outfit.engine.AssemblyRequest;
import com.sewlect.outfit.engine.AssemblyResult;
import com.sewlect.outfit.engine.AssemblyStats;
import com.sewlect.outfit.engine.FeedAssembly;
import com.sewlect.outfit.engine.OutfitAssemblyEngine;
import com.sewlect.outfit.engine.SeasonBias;
import com.sewlect.outfit.engine.VarietyProfile;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.enums.OutfitSource;
import com.sewlect.outfit.properties.OutfitEngineProperties;
import com.sewlect.outfit.properties.OutfitGenerationProperties;
import com.sewlect.outfit.service.OutfitPersistenceService.PersistenceCandidate;
import com.sewlect.outfit.support.BudgetCeilingResolver;
import com.sewlect.outfit.support.OutfitGenderFilterResolver;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.ZoneId;
import java.util.EnumSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class OutfitCandidateGeneratorTest {

    private static final int BATCH_SIZE = 50;
    private static final int RECENT_WINDOW = 2;
    private static final int EXPOSURE_WINDOW = 3;

    @Mock
    private OutfitAssemblyEngine engine;
    @Mock
    private SeasonBias seasonBias;
    @Mock
    private FeedHistorySource feedHistorySource;
    @Mock
    private ProductStyleTagQueryService productStyleTagQueryService;
    @Mock
    private OutfitPersistenceService outfitPersistenceService;

    private OutfitCandidateGenerator generator;
    private final UUID userId = UUID.randomUUID();

    @BeforeEach
    void setUp() {
        OutfitGenerationProperties generationProperties = new OutfitGenerationProperties(BATCH_SIZE, 500,
                new BigDecimal("0.10"));
        OutfitEngineProperties engineProperties = new OutfitEngineProperties(0.7,
                new OutfitEngineProperties.Outerwear(0.1, 0.5, 0.9), 0.4, 40, 2,
                new OutfitEngineProperties.Feed(8, 0.05, 0.8, RECENT_WINDOW, EXPOSURE_WINDOW, 4),
                new OutfitEngineProperties.Search(5, 0.03, 0.6),
                new OutfitEngineProperties.Season(ZoneId.of("Europe/Bucharest"), List.of(12, 1, 2),
                        List.of(6, 7, 8)));
        generator = new OutfitCandidateGenerator(engine, seasonBias, feedHistorySource, productStyleTagQueryService,
                new OutfitBatchPersistenceService(outfitPersistenceService),
                new OutfitGenderFilterResolver(), new BudgetCeilingResolver(generationProperties),
                engineProperties);
        lenient().when(seasonBias.startWarmth(any(Boolean.class))).thenReturn(Set.of());
    }

    @Test
    void generate_asksTheEngineForAFeedBatchForTheShoppersAudienceAndBudget() {
        UserProfile profile = profile(Sex.FEMALE, new BigDecimal("100"));
        when(engine.assemble(any())).thenReturn(new AssemblyResult(List.of(), new AssemblyStats(0, 0, 0, 0)));

        generator.generate(profile, batch(Set.of()));

        AssemblyRequest request = capturedRequest();
        assertThat(request.variety()).isEqualTo(VarietyProfile.FEED);
        assertThat(request.source()).isEqualTo(OutfitSource.PROFILE_GENERATED);
        assertThat(request.batchSize()).isEqualTo(BATCH_SIZE);
        assertThat(request.genders()).containsExactlyInAnyOrder("Women", "Unisex");
        assertThat(request.priceCeiling()).isEqualByComparingTo("110.00");
        assertThat(request.relaxedRules()).isEmpty();
        assertThat(request.feed()).isNotNull();
        assertThat(request.feed().userId()).isEqualTo(userId);
    }

    @Test
    void generate_passesTheSeasonsStartWarmthForTheShoppersSetting() {
        UserProfile profile = profile(Sex.MALE, null);
        profile.setMatchCurrentSeason(false);
        when(seasonBias.startWarmth(false)).thenReturn(Set.of());
        UserProfile seasonal = profile(Sex.MALE, null);
        when(seasonBias.startWarmth(true)).thenReturn(EnumSet.of(Warmth.MEDIUM, Warmth.HEAVY));
        when(engine.assemble(any())).thenReturn(new AssemblyResult(List.of(), new AssemblyStats(0, 0, 0, 0)));

        generator.generate(profile, batch(Set.of()));
        generator.generate(seasonal, batch(Set.of()));

        ArgumentCaptor<AssemblyRequest> captor = ArgumentCaptor.forClass(AssemblyRequest.class);
        verify(engine, times(2)).assemble(captor.capture());
        assertThat(captor.getAllValues().get(0).feed().startWarmth()).isEmpty();
        assertThat(captor.getAllValues().get(1).feed().startWarmth()).containsExactlyInAnyOrder(Warmth.MEDIUM,
                Warmth.HEAVY);
    }

    @Test
    void generate_preferredProductsComeFromTheBatchesStyleTags() {
        UUID minimalist = UUID.randomUUID();
        UUID productId = UUID.randomUUID();
        when(productStyleTagQueryService.findProductIdsByStyleTagIds(Set.of(minimalist)))
                .thenReturn(List.of(productId));
        when(engine.assemble(any())).thenReturn(new AssemblyResult(List.of(), new AssemblyStats(0, 0, 0, 0)));

        generator.generate(profile(Sex.OTHER, null), batch(Set.of(minimalist)));

        assertThat(capturedRequest().feed().preferredProductIds()).containsExactly(productId);
        assertThat(capturedRequest().feed().preferredStartsOnly()).isFalse();
    }

    @Test
    void generate_noStylePreferences_neverLooksUpProducts() {
        when(engine.assemble(any())).thenReturn(new AssemblyResult(List.of(), new AssemblyStats(0, 0, 0, 0)));

        generator.generate(profile(Sex.OTHER, null), batch(Set.of()));

        assertThat(capturedRequest().feed().preferredProductIds()).isEmpty();
        verifyNoInteractions(productStyleTagQueryService);
    }

    @Test
    void generate_historyKeepsTheRecentWindowForVarietyAndCountsExposureOverItsOwnWindow() {
        UUID shoes = UUID.randomUUID();
        UUID top = UUID.randomUUID();
        List<Set<UUID>> newestFirst = List.of(Set.of(shoes, top), Set.of(shoes), Set.of(shoes, UUID.randomUUID()));
        when(feedHistorySource.recentItemSets(userId, EXPOSURE_WINDOW)).thenReturn(newestFirst);
        when(engine.assemble(any())).thenReturn(new AssemblyResult(List.of(), new AssemblyStats(0, 0, 0, 0)));

        generator.generate(profile(Sex.OTHER, null), batch(Set.of()));

        FeedAssembly feed = capturedRequest().feed();
        assertThat(feed.history().recentItemSets()).containsExactly(newestFirst.get(0), newestFirst.get(1));
        assertThat(feed.history().exposureCounts()).containsEntry(shoes, 3).containsEntry(top, 1);
    }

    @Test
    void generate_persistsWhatTheEngineBuiltAndReturnsItWithTheStats() {
        PersistenceCandidate candidate = new PersistenceCandidate(List.of(), null, "hash",
                OutfitSource.PROFILE_GENERATED);
        AssemblyStats stats = new AssemblyStats(12, 3, 2, 1);
        when(engine.assemble(any())).thenReturn(new AssemblyResult(List.of(candidate), stats));
        Outfit outfit = Outfit.builder().id(UUID.randomUUID()).build();
        when(outfitPersistenceService.saveOrReuseBatch(List.of(candidate))).thenReturn(List.of(outfit));

        GeneratedOutfits generated = generator.generate(profile(Sex.OTHER, null), batch(Set.of()));

        assertThat(generated.outfits()).containsExactly(outfit);
        assertThat(generated.itemSets()).containsExactly(Set.of());
        assertThat(generated.stats()).isEqualTo(stats);
    }

    @Test
    void generate_aNewStylesBatch_startsOnlyFromItsTagsAndCountsTheShownOutfitsAsExposure() {
        UUID tag = UUID.randomUUID();
        UUID shoes = UUID.randomUUID();
        when(feedHistorySource.recentItemSets(userId, EXPOSURE_WINDOW)).thenReturn(List.of(Set.of(shoes)));
        when(engine.assemble(any())).thenReturn(new AssemblyResult(List.of(), new AssemblyStats(0, 0, 0, 0)));

        generator.generate(profile(Sex.OTHER, null), FeedBatch.newStyles(7, Set.of(tag), List.of(Set.of(shoes))));

        AssemblyRequest request = capturedRequest();
        assertThat(request.batchSize()).isEqualTo(7);
        assertThat(request.feed().preferredStartsOnly()).isTrue();
        assertThat(request.feed().batchItemSets()).isEmpty();
        assertThat(request.feed().history().exposureCounts()).containsEntry(shoes, 2);
        assertThat(request.feed().history().recentItemSets()).containsExactly(Set.of(shoes));
    }

    @Test
    void generate_aForYouBatch_handsTheEngineWhatTheRefillAlreadyBuilt() {
        Set<UUID> built = Set.of(UUID.randomUUID(), UUID.randomUUID());
        when(engine.assemble(any())).thenReturn(new AssemblyResult(List.of(), new AssemblyStats(0, 0, 0, 0)));

        generator.generate(profile(Sex.OTHER, null), FeedBatch.forYou(3, Set.of(), List.of(built), List.of()));

        assertThat(capturedRequest().feed().batchItemSets()).containsExactly(built);
        assertThat(capturedRequest().feed().history().exposureCounts()).isEmpty();
    }

    private static FeedBatch batch(Set<UUID> styleTagIds) {
        return FeedBatch.forYou(BATCH_SIZE, styleTagIds, List.of(), List.of());
    }

    private AssemblyRequest capturedRequest() {
        ArgumentCaptor<AssemblyRequest> captor = ArgumentCaptor.forClass(AssemblyRequest.class);
        verify(engine).assemble(captor.capture());
        return captor.getValue();
    }

    private UserProfile profile(Sex sex, BigDecimal budget) {
        return UserProfile.builder().userId(userId).sex(sex).averageBudgetPerOutfit(budget).build();
    }
}
