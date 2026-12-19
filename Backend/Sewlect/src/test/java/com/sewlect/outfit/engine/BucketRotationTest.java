package com.sewlect.outfit.engine;

import org.junit.jupiter.api.Test;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.Random;
import java.util.Set;
import java.util.UUID;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;

class BucketRotationTest {

    @Test
    void next_takesOneFromEachBucketBeforeComingBackToAny() {
        List<UUID> big = ids(20);
        List<UUID> small = ids(1);
        List<UUID> medium = ids(3);
        BucketRotation rotation = new BucketRotation(List.of(big, small, medium), new Random(7));

        Set<String> firstRound = new HashSet<>();
        for (int i = 0; i < 3; i++) {
            UUID drawn = rotation.next(id -> true).orElseThrow();
            firstRound.add(big.contains(drawn) ? "big" : small.contains(drawn) ? "small" : "medium");
        }

        assertThat(firstRound).containsExactlyInAnyOrder("big", "small", "medium");
    }

    @Test
    void next_skipsUnusableMembersAndDropsExhaustedBuckets() {
        List<UUID> bucket = ids(5);
        UUID usable = bucket.get(3);
        BucketRotation rotation = new BucketRotation(List.of(bucket), new Random(3));

        assertThat(rotation.next(usable::equals)).contains(usable);
        assertThat(rotation.next(id -> false)).isEmpty();
        assertThat(rotation.isEmpty()).isTrue();
    }

    @Test
    void next_aMemberRejectedOnceIsNeverOfferedAgain() {
        List<UUID> bucket = ids(4);
        BucketRotation rotation = new BucketRotation(List.of(bucket), new Random(11));
        List<UUID> rejected = new ArrayList<>();

        Optional<UUID> drawn = rotation.next(id -> {
            if (rejected.size() < 2) {
                rejected.add(id);
                return false;
            }
            return true;
        });
        List<UUID> offeredLater = new ArrayList<>();
        rotation.next(id -> {
            offeredLater.add(id);
            return false;
        });

        assertThat(drawn).isPresent();
        assertThat(offeredLater).doesNotContainAnyElementsOf(rejected);
    }

    @Test
    void emptyBuckets_areIgnored() {
        BucketRotation rotation = new BucketRotation(List.of(List.of(), List.of()), new Random(1));

        assertThat(rotation.isEmpty()).isTrue();
        assertThat(rotation.next(id -> true)).isEmpty();
    }

    @Test
    void theCallersListsAreNotChanged() {
        List<UUID> bucket = ids(3);
        List<UUID> copy = List.copyOf(bucket);
        BucketRotation rotation = new BucketRotation(List.of(bucket), new Random(5));

        rotation.next(id -> false);

        assertThat(bucket).isEqualTo(copy);
    }

    private static List<UUID> ids(int count) {
        return new ArrayList<>(IntStream.range(0, count).mapToObj(i -> UUID.randomUUID()).toList());
    }
}
