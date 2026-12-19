package com.sewlect.outfit.engine;

import com.sewlect.outfit.enums.OutfitSource;
import com.sewlect.outfit.enums.RelaxableRule;
import org.jspecify.annotations.Nullable;

import java.math.BigDecimal;
import java.util.List;
import java.util.Set;

public record AssemblyRequest(
        Set<String> genders,
        BigDecimal priceCeiling,
        VarietyProfile variety,
        OutfitSource source,
        Set<RelaxableRule> relaxedRules,
        List<List<PlannedSlot>> plans,
        int batchSize,
        @Nullable FeedAssembly feed
) {

    public AssemblyRequest {
        genders = Set.copyOf(genders);
        relaxedRules = Set.copyOf(relaxedRules);
        plans = plans.stream().map(List::copyOf).toList();
    }

    public static AssemblyRequest forFeed(Set<String> genders, BigDecimal priceCeiling, int batchSize,
                                          FeedAssembly feed) {
        return new AssemblyRequest(genders, priceCeiling, VarietyProfile.FEED, OutfitSource.PROFILE_GENERATED,
                Set.of(), List.of(), batchSize, feed);
    }

    public static AssemblyRequest forSearch(Set<String> genders, BigDecimal priceCeiling, int batchSize,
                                            List<List<PlannedSlot>> plans, Set<RelaxableRule> relaxedRules) {
        return new AssemblyRequest(genders, priceCeiling, VarietyProfile.SEARCH, OutfitSource.AI_PROMPT,
                relaxedRules, plans, batchSize, null);
    }

    public FeedHistory history() {
        return feed != null ? feed.history() : FeedHistory.NONE;
    }
}
