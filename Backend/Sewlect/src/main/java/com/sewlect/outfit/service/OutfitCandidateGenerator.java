package com.sewlect.outfit.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.service.ProductStyleTagQueryService;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.outfit.domain.FeedBatch;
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
import java.util.stream.Collectors;

@Slf4j
@Service
@AllArgsConstructor
@EnableConfigurationProperties({OutfitGenerationProperties.class, OutfitEngineProperties.class})
public class OutfitCandidateGenerator {

    private final OutfitAssemblyEngine engine;
    private final SeasonBias seasonBias;
    private final FeedHistorySource feedHistorySource;
    private final ProductStyleTagQueryService productStyleTagQueryService;
    private final OutfitBatchPersistenceService outfitBatchPersistenceService;
    private final OutfitGenderFilterResolver genderFilterResolver;
    private final BudgetCeilingResolver budgetCeilingResolver;
    private final OutfitEngineProperties engineProperties;

    public GeneratedOutfits generate(UserProfile profile, FeedBatch batch) {
        UUID userId = profile.getUserId();
        Set<String> genders = genderFilterResolver.allowedGenders(profile.getSex());
        BigDecimal priceCeiling = budgetCeilingResolver.resolve(profile.getAverageBudgetPerOutfit());
        FeedAssembly feed = new FeedAssembly(userId, productIdsTagged(batch.startStyleTagIds()),
                batch.startsOnlyWithThoseTags(), seasonBias.startWarmth(profile.isMatchCurrentSeason()),
                history(userId, batch.shownItemSets()), batch.builtItemSets());

        AssemblyResult result = engine.assemble(
                AssemblyRequest.forFeed(genders, priceCeiling, batch.size(), feed));
        if (result.outfits().size() < batch.size()) {
            log.warn("Feed generation for user {} built {}/{} outfits in {} attempts",
                    userId, result.outfits().size(), batch.size(), result.stats().attempts());
        }
        List<Set<UUID>> itemSets = result.outfits().stream()
                .map(candidate -> candidate.products().stream().map(Product::getId).collect(Collectors.toSet()))
                .toList();
        return new GeneratedOutfits(outfitBatchPersistenceService.persistWithSingleRetry(result.outfits()), itemSets,
                result.stats());
    }

    private Set<UUID> productIdsTagged(Set<UUID> styleTagIds) {
        if (styleTagIds.isEmpty()) {
            return Set.of();
        }
        return Set.copyOf(productStyleTagQueryService.findProductIdsByStyleTagIds(styleTagIds));
    }

    private FeedHistory history(UUID userId, List<Set<UUID>> shownAlongside) {
        OutfitEngineProperties.Feed windows = engineProperties.feed();
        List<Set<UUID>> newestFirst = feedHistorySource.recentItemSets(userId,
                Math.max(windows.recentWindow(), windows.exposureWindow()));
        Map<UUID, Integer> exposure = new HashMap<>();
        newestFirst.stream()
                .limit(windows.exposureWindow())
                .forEach(itemSet -> countInto(exposure, itemSet));
        shownAlongside.forEach(itemSet -> countInto(exposure, itemSet));
        return new FeedHistory(newestFirst.stream().limit(windows.recentWindow()).toList(), exposure);
    }

    private static void countInto(Map<UUID, Integer> exposure, Set<UUID> itemSet) {
        itemSet.forEach(productId -> exposure.merge(productId, 1, Integer::sum));
    }
}
