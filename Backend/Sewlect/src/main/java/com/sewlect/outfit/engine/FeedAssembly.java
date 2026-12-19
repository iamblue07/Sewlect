package com.sewlect.outfit.engine;

import com.sewlect.common.taxonomy.enums.Warmth;

import java.util.List;
import java.util.Set;
import java.util.UUID;

public record FeedAssembly(
        UUID userId,
        Set<UUID> preferredProductIds,
        boolean preferredStartsOnly,
        Set<Warmth> startWarmth,
        FeedHistory history,
        List<Set<UUID>> batchItemSets
) {

    public FeedAssembly {
        preferredProductIds = Set.copyOf(preferredProductIds);
        startWarmth = Set.copyOf(startWarmth);
        batchItemSets = List.copyOf(batchItemSets);
    }
}
