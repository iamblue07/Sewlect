package com.sewlect.outfit.engine;

import com.sewlect.common.taxonomy.enums.Warmth;

import java.util.Set;
import java.util.UUID;

public record FeedAssembly(
        UUID userId,
        Set<UUID> preferredProductIds,
        Set<Warmth> startWarmth,
        FeedHistory history
) {

    public FeedAssembly {
        preferredProductIds = Set.copyOf(preferredProductIds);
        startWarmth = Set.copyOf(startWarmth);
    }
}
