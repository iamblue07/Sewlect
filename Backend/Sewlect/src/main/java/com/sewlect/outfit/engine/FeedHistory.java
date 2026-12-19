package com.sewlect.outfit.engine;

import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

public record FeedHistory(
        List<Set<UUID>> recentItemSets,
        Map<UUID, Integer> exposureCounts
) {

    public static final FeedHistory NONE = new FeedHistory(List.of(), Map.of());

    public FeedHistory {
        recentItemSets = List.copyOf(recentItemSets);
        exposureCounts = Map.copyOf(exposureCounts);
    }
}
