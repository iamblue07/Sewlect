package com.sewlect.outfit.engine;

import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.List;
import java.util.Optional;
import java.util.Random;
import java.util.UUID;
import java.util.function.Predicate;

final class BucketRotation {

    private final List<List<UUID>> buckets;
    private final Random random;
    private int cursor;

    BucketRotation(Collection<List<UUID>> buckets, Random random) {
        this.buckets = new ArrayList<>();
        buckets.stream()
                .filter(bucket -> !bucket.isEmpty())
                .forEach(bucket -> this.buckets.add(new ArrayList<>(bucket)));
        this.random = random;
        Collections.shuffle(this.buckets, random);
    }

    boolean isEmpty() {
        return buckets.isEmpty();
    }

    Optional<UUID> next(Predicate<UUID> usable) {
        while (!buckets.isEmpty()) {
            if (cursor >= buckets.size()) {
                cursor = 0;
            }
            List<UUID> bucket = buckets.get(cursor);
            Optional<UUID> drawn = drawFrom(bucket, usable);
            if (bucket.isEmpty()) {
                buckets.remove(cursor);
            } else {
                cursor++;
            }
            if (drawn.isPresent()) {
                return drawn;
            }
        }
        return Optional.empty();
    }

    private Optional<UUID> drawFrom(List<UUID> bucket, Predicate<UUID> usable) {
        while (!bucket.isEmpty()) {
            int index = random.nextInt(bucket.size());
            UUID candidate = bucket.get(index);
            if (usable.test(candidate)) {
                return Optional.of(candidate);
            }
            bucket.set(index, bucket.getLast());
            bucket.removeLast();
        }
        return Optional.empty();
    }
}
