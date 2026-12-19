package com.sewlect.outfit.engine;

import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

final class BatchVariety {

    private final int minDifferingPieces;
    private final int maxBatchUses;
    private final int exposureMax;
    private final List<Set<UUID>> recentItemSets;
    private final Map<UUID, Integer> exposure;
    private final List<Set<UUID>> built = new ArrayList<>();
    private final Map<UUID, Integer> batchUses = new HashMap<>();
    private final Set<UUID> unavailable = new HashSet<>();

    BatchVariety(FeedHistory history, int minDifferingPieces, int maxBatchUses, int exposureMax) {
        this.minDifferingPieces = minDifferingPieces;
        this.maxBatchUses = maxBatchUses;
        this.exposureMax = exposureMax;
        this.recentItemSets = history.recentItemSets();
        this.exposure = new HashMap<>(history.exposureCounts());
        exposure.forEach((productId, count) -> {
            if (count >= exposureMax) {
                unavailable.add(productId);
            }
        });
    }

    boolean available(UUID productId) {
        return !unavailable.contains(productId);
    }

    Set<UUID> unavailable() {
        return Collections.unmodifiableSet(unavailable);
    }

    boolean differsEnough(Collection<UUID> outfit) {
        return built.stream().allMatch(other -> differing(outfit, other) >= minDifferingPieces)
                && recentItemSets.stream().allMatch(other -> differing(outfit, other) >= minDifferingPieces);
    }

    void record(Collection<UUID> outfit) {
        built.add(Set.copyOf(outfit));
        for (UUID productId : outfit) {
            int uses = batchUses.merge(productId, 1, Integer::sum);
            int shown = exposure.merge(productId, 1, Integer::sum);
            if (uses >= maxBatchUses || shown >= exposureMax) {
                unavailable.add(productId);
            }
        }
    }

    private static long differing(Collection<UUID> outfit, Set<UUID> other) {
        return outfit.stream().filter(productId -> !other.contains(productId)).count();
    }
}
