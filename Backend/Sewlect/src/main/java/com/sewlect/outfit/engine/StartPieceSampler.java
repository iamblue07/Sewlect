package com.sewlect.outfit.engine;

import com.sewlect.catalog.domain.StartPiece;
import com.sewlect.outfit.support.ColorFamily;
import org.jspecify.annotations.Nullable;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import java.util.Random;
import java.util.Set;
import java.util.UUID;
import java.util.function.Predicate;

final class StartPieceSampler {

    private final BucketRotation all;
    private final BucketRotation preferred;
    private final double preferredProbability;
    private final Random random;

    StartPieceSampler(List<StartPiece> pool, Set<UUID> preferredProductIds, double preferredProbability,
                      Random random) {
        this.all = new BucketRotation(bucket(pool).values(), random);
        this.preferred = new BucketRotation(bucket(pool.stream()
                .filter(piece -> preferredProductIds.contains(piece.id()))
                .toList()).values(), random);
        this.preferredProbability = preferredProbability;
        this.random = random;
    }

    boolean isEmpty() {
        return all.isEmpty();
    }

    Optional<UUID> next(Predicate<UUID> usable) {
        if (!preferred.isEmpty() && random.nextDouble() < preferredProbability) {
            Optional<UUID> drawn = preferred.next(usable);
            if (drawn.isPresent()) {
                return drawn;
            }
        }
        return all.next(usable);
    }

    private static Map<BucketKey, List<UUID>> bucket(List<StartPiece> pool) {
        Map<BucketKey, List<UUID>> buckets = new LinkedHashMap<>();
        for (StartPiece piece : pool) {
            BucketKey key = new BucketKey(Objects.toString(piece.articleType(), ""),
                    ColorFamily.classify(piece.primaryColor()).bucketKey(), piece.firstStyleTagId());
            buckets.computeIfAbsent(key, ignored -> new ArrayList<>()).add(piece.id());
        }
        return buckets;
    }

    private record BucketKey(String articleType, String colorFamily, @Nullable UUID styleTag) {
    }
}
