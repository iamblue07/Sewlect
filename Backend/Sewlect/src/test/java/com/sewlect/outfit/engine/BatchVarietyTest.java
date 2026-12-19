package com.sewlect.outfit.engine;

import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class BatchVarietyTest {

    private final UUID top = UUID.randomUUID();
    private final UUID bottom = UUID.randomUUID();
    private final UUID shoes = UUID.randomUUID();
    private final UUID otherTop = UUID.randomUUID();
    private final UUID otherBottom = UUID.randomUUID();

    @Test
    void productsShownTooOftenRecently_areUnavailableFromTheStart() {
        BatchVariety variety = new BatchVariety(new FeedHistory(List.of(), Map.of(top, 4, bottom, 3)), 2, 2, 4);

        assertThat(variety.available(top)).isFalse();
        assertThat(variety.available(bottom)).isTrue();
        assertThat(variety.unavailable()).containsExactly(top);
    }

    @Test
    void record_aProductUsedUpToTheBatchCap_becomesUnavailable() {
        BatchVariety variety = new BatchVariety(FeedHistory.NONE, 2, 2, 100);

        variety.record(List.of(top, bottom, shoes));
        assertThat(variety.available(shoes)).isTrue();
        variety.record(List.of(otherTop, otherBottom, shoes));

        assertThat(variety.available(shoes)).isFalse();
        assertThat(variety.available(top)).isTrue();
    }

    @Test
    void record_countsTowardsTheExposureCapOnTopOfTheHistory() {
        BatchVariety variety = new BatchVariety(new FeedHistory(List.of(), Map.of(shoes, 3)), 2, 10, 4);

        assertThat(variety.available(shoes)).isTrue();
        variety.record(List.of(top, bottom, shoes));

        assertThat(variety.available(shoes)).isFalse();
    }

    @Test
    void differsEnough_comparesWithEveryOutfitAlreadyBuiltInTheBatch() {
        BatchVariety variety = new BatchVariety(FeedHistory.NONE, 2, 10, 100);
        variety.record(List.of(top, bottom, shoes));

        assertThat(variety.differsEnough(List.of(otherTop, bottom, shoes))).isFalse();
        assertThat(variety.differsEnough(List.of(otherTop, otherBottom, shoes))).isTrue();
    }

    @Test
    void differsEnough_comparesWithTheRecentlyQueuedOutfitsToo() {
        BatchVariety variety = new BatchVariety(new FeedHistory(List.of(Set.of(top, bottom, shoes)), Map.of()),
                2, 10, 100);

        assertThat(variety.differsEnough(List.of(top, bottom, shoes))).isFalse();
        assertThat(variety.differsEnough(List.of(top, otherBottom, UUID.randomUUID()))).isTrue();
    }

    @Test
    void differsEnough_aSmallerOutfitInsideABiggerOne_isTooClose() {
        BatchVariety variety = new BatchVariety(FeedHistory.NONE, 2, 10, 100);
        variety.record(List.of(top, bottom, shoes, UUID.randomUUID()));

        assertThat(variety.differsEnough(List.of(top, bottom, shoes))).isFalse();
    }
}
