package com.sewlect.feed.service;

import com.sewlect.catalog.repository.ProductSlotQueryRepository;
import com.sewlect.catalog.service.ProductSearchService;
import com.sewlect.catalog.service.ProductStyleTagQueryService;
import com.sewlect.common.config.CommonBeansConfig;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.feed.domain.FeedRefill;
import com.sewlect.feed.enums.FeedSource;
import com.sewlect.feed.properties.FeedMixProperties;
import com.sewlect.feed.properties.FeedNewStylesProperties;
import com.sewlect.feed.properties.FeedPopularProperties;
import com.sewlect.feed.support.FeedMix;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.enums.Sex;
import com.sewlect.identity.service.UserStylePreferenceQueryService;
import com.sewlect.outfit.domain.FeedBatch;
import com.sewlect.outfit.engine.CompatibleSlotSearch;
import com.sewlect.outfit.engine.OutfitAssemblyEngine;
import com.sewlect.outfit.engine.SeasonBias;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.rules.OutfitRules;
import com.sewlect.outfit.service.OutfitBatchPersistenceService;
import com.sewlect.outfit.service.OutfitCandidateGenerator;
import com.sewlect.outfit.service.OutfitCompatibilityScorer;
import com.sewlect.outfit.service.OutfitDefectService;
import com.sewlect.outfit.service.OutfitInsertService;
import com.sewlect.outfit.service.OutfitItemQueryService;
import com.sewlect.outfit.service.OutfitPersistenceService;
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
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.context.annotation.Import;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import java.math.BigDecimal;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.entry;

@DataJpaTest
@Transactional(propagation = Propagation.NOT_SUPPORTED)
@Import({JpaAuditingConfig.class, CommonBeansConfig.class, ProductSlotQueryRepository.class, ProductSearchService.class,
        CompatibleSlotSearch.class, OutfitRules.class, OutfitCompatibilityScorer.class, OutfitItemSetHasher.class,
        OutfitAssemblyEngine.class, SeasonBias.class, FeedHistoryService.class, ProductStyleTagQueryService.class,
        UserStylePreferenceQueryService.class, OutfitBatchPersistenceService.class, OutfitPersistenceService.class,
        OutfitInsertService.class, OutfitItemAssembler.class, OutfitGenderFilterResolver.class,
        BudgetCeilingResolver.class, OutfitCandidateGenerator.class, OutfitDefectService.class,
        OutfitItemQueryService.class, OutfitShapeValidator.class, OutfitPopularityService.class,
        PopularOutfitQueryService.class, PopularFeedService.class, FeedRankingService.class, FeedMix.class,
        FeedRefillComposer.class, FeedEntryPersistenceService.class})
class MixedFeedRefillIntegrationTest extends AbstractPostgresIntegrationTest {

    @Autowired
    private FeedMixProperties mixProperties;

    @Autowired
    private FeedPopularProperties popularProperties;

    @Autowired
    private FeedNewStylesProperties newStylesProperties;

    @Autowired
    private FeedRefillComposer composer;

    @Autowired
    private FeedEntryPersistenceService persistenceService;

    @Autowired
    private OutfitCandidateGenerator generator;

    @Autowired
    private OutfitPopularityService popularityService;

    @Autowired
    private EntityManager entityManager;

    @Autowired
    private PlatformTransactionManager transactionManager;

    private TransactionTemplate transaction;

    @BeforeEach
    void setUp() {
        transaction = new TransactionTemplate(transactionManager);
        transaction.executeWithoutResult(status -> {
            EngineCatalogSeed.seed(entityManager, 150);
            MixedFeedSeed.tagSeededProducts(entityManager);
        });
    }

    @AfterEach
    void tearDown() {
        transaction.executeWithoutResult(status -> MixedFeedSeed.clear(entityManager));
        popularityService.refresh();
    }

    @Test
    void theMixKeysBind_evenWhereAShareIsAlsoTheStartOfAPrefix() {
        assertThat(mixProperties).isEqualTo(new FeedMixProperties(6, 3, 1));
        assertThat(popularProperties).isEqualTo(new FeedPopularProperties(2, 4));
        assertThat(newStylesProperties).isEqualTo(new FeedNewStylesProperties(2));
    }

    @Test
    void aRefill_mixesTheThreeSourcesAndStoresThem() {
        List<UUID> popular = generator.generate(profile(UUID.randomUUID()),
                FeedBatch.forYou(12, Set.of(), List.of(), List.of())).outfits().stream()
                .map(Outfit::getId).toList();
        transaction.executeWithoutResult(status -> MixedFeedSeed.likeByTwoOthers(entityManager, popular));
        popularityService.refresh();
        UUID userId = transaction.execute(status -> MixedFeedSeed.shopper(entityManager));

        FeedRefill refill = composer.compose(profile(userId));
        int saved = persistenceService.enqueue(userId, refill.outfits(), refill.rankScores(), refill.sources());

        assertThat(refill.built()).containsOnly(entry(FeedSource.FOR_YOU, 30), entry(FeedSource.NEW_STYLES, 15),
                entry(FeedSource.LIKED_BY_OTHERS, 5));
        assertThat(saved).isEqualTo(50);
        assertThat(refill.outfits().stream()
                .filter(outfit -> refill.sources().get(outfit.getId()) == FeedSource.LIKED_BY_OTHERS)
                .map(Outfit::getId)).isSubsetOf(popular);
        List<String> stored = transaction.execute(status -> entityManager.createNativeQuery(
                        "SELECT source FROM feed_entries WHERE user_id = :userId ORDER BY position", String.class)
                .setParameter("userId", userId)
                .getResultList()
                .stream().map(String.class::cast).toList());
        assertThat(stored).hasSize(50);
        assertThat(IntStream.range(1, stored.size()).noneMatch(i -> stored.get(i).equals("LIKED_BY_OTHERS")
                && stored.get(i - 1).equals("LIKED_BY_OTHERS"))).isTrue();
        assertThat(IntStream.range(3, stored.size()).noneMatch(i -> stored.subList(i - 3, i + 1).stream()
                .allMatch("FOR_YOU"::equals))).isTrue();
    }

    private static UserProfile profile(UUID userId) {
        return UserProfile.builder().userId(userId).sex(Sex.OTHER)
                .averageBudgetPerOutfit(new BigDecimal("300")).build();
    }
}
