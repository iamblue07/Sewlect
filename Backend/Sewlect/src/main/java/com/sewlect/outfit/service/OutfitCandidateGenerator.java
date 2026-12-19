package com.sewlect.outfit.service;

import com.sewlect.catalog.service.ProductStyleTagQueryService;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.service.UserStylePreferenceQueryService;
import com.sewlect.outfit.domain.GeneratedOutfits;
import com.sewlect.outfit.engine.AssemblyRequest;
import com.sewlect.outfit.engine.AssemblyResult;
import com.sewlect.outfit.engine.FeedAssembly;
import com.sewlect.outfit.engine.FeedHistory;
import com.sewlect.outfit.engine.OutfitAssemblyEngine;
import com.sewlect.outfit.engine.SeasonBias;
import com.sewlect.outfit.properties.OutfitEngineProperties;
import com.sewlect.outfit.properties.OutfitGenerationProperties;
import com.sewlect.outfit.support.BudgetCeilingResolver;
import com.sewlect.outfit.support.OutfitGenderFilterResolver;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor
@EnableConfigurationProperties({OutfitGenerationProperties.class, OutfitEngineProperties.class})
public class OutfitCandidateGenerator {

    private final OutfitAssemblyEngine engine;
    private final SeasonBias seasonBias;
    private final FeedHistorySource feedHistorySource;
    private final ProductStyleTagQueryService productStyleTagQueryService;
    private final UserStylePreferenceQueryService userStylePreferenceQueryService;
    private final OutfitBatchPersistenceService outfitBatchPersistenceService;
    private final OutfitGenderFilterResolver genderFilterResolver;
    private final BudgetCeilingResolver budgetCeilingResolver;
    private final OutfitGenerationProperties generationProperties;
    private final OutfitEngineProperties engineProperties;

    public GeneratedOutfits generate(UserProfile profile) {
        UUID userId = profile.getUserId();
        Set<String> genders = genderFilterResolver.allowedGenders(profile.getSex());
        BigDecimal priceCeiling = budgetCeilingResolver.resolve(profile.getAverageBudgetPerOutfit());
        FeedAssembly feed = new FeedAssembly(userId, preferredProductIds(userId),
                seasonBias.startWarmth(profile.isMatchCurrentSeason()), history(userId));

        AssemblyResult result = engine.assemble(
                AssemblyRequest.forFeed(genders, priceCeiling, generationProperties.batchSize(), feed));
        if (result.outfits().size() < generationProperties.batchSize()) {
            log.warn("Feed generation for user {} built {}/{} outfits in {} attempts",
                    userId, result.outfits().size(), generationProperties.batchSize(), result.stats().attempts());
        }
        return new GeneratedOutfits(outfitBatchPersistenceService.persistWithSingleRetry(result.outfits()),
                result.stats());
    }

    private Set<UUID> preferredProductIds(UUID userId) {
        Set<UUID> preferredStyleTagIds = userStylePreferenceQueryService.findPreferredStyleTagIds(userId);
        if (preferredStyleTagIds.isEmpty()) {
            return Set.of();
        }
        return Set.copyOf(productStyleTagQueryService.findProductIdsByStyleTagIds(preferredStyleTagIds));
    }

    private FeedHistory history(UUID userId) {
        OutfitEngineProperties.Feed windows = engineProperties.feed();
        List<Set<UUID>> newestFirst = feedHistorySource.recentItemSets(userId,
                Math.max(windows.recentWindow(), windows.exposureWindow()));
        Map<UUID, Integer> exposure = new HashMap<>();
        newestFirst.stream()
                .limit(windows.exposureWindow())
                .forEach(itemSet -> itemSet.forEach(productId -> exposure.merge(productId, 1, Integer::sum)));
        return new FeedHistory(newestFirst.stream().limit(windows.recentWindow()).toList(), exposure);
    }
}
