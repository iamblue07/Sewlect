package com.sewlect.outfit.engine;

import com.sewlect.catalog.entity.Product;
import org.junit.jupiter.api.Test;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class WeightedPickerTest {

    private static final int DRAWS = 10_000;

    private final ScoredCandidate best = candidate(0.90);
    private final ScoredCandidate second = candidate(0.85);
    private final ScoredCandidate third = candidate(0.80);
    private final ScoredCandidate weak = candidate(0.10);

    @Test
    void pick_noCandidates_isEmpty() {
        assertThat(WeightedPicker.pick(List.of(), 3, 0.05, new Random(1))).isEmpty();
    }

    @Test
    void pick_neverReachesBelowTheTopK() {
        Map<ScoredCandidate, Integer> counts = draw(List.of(weak, third, best, second), 3, 1.0);

        assertThat(counts).doesNotContainKey(weak);
        assertThat(counts).containsKeys(best, second, third);
    }

    @Test
    void pick_aLowTemperature_almostAlwaysTakesTheBest() {
        Map<ScoredCandidate, Integer> counts = draw(List.of(third, second, best), 3, 0.005);

        assertThat(counts.getOrDefault(best, 0)).isGreaterThan(DRAWS * 99 / 100);
    }

    @Test
    void pick_aHigherTemperature_spreadsThePicksWhileStillFavouringTheBest() {
        Map<ScoredCandidate, Integer> counts = draw(List.of(third, second, best), 3, 0.05);

        assertThat(counts.get(best)).isGreaterThan(counts.get(second));
        assertThat(counts.get(second)).isGreaterThan(counts.get(third));
        assertThat(counts.get(third)).isGreaterThan(DRAWS / 20);
    }

    @Test
    void pick_theDrawWalksTheWeightsFromTheBestDown() {
        Random lowest = fixedDraw(0.0);
        Random highest = fixedDraw(0.999_999);

        assertThat(WeightedPicker.pick(List.of(third, best, second), 3, 0.05, lowest)).contains(best);
        assertThat(WeightedPicker.pick(List.of(third, best, second), 3, 0.05, highest)).contains(third);
    }

    private Map<ScoredCandidate, Integer> draw(List<ScoredCandidate> candidates, int topK, double temperature) {
        Random random = new Random(42);
        Map<ScoredCandidate, Integer> counts = new HashMap<>();
        for (int i = 0; i < DRAWS; i++) {
            WeightedPicker.pick(candidates, topK, temperature, random)
                    .ifPresent(picked -> counts.merge(picked, 1, Integer::sum));
        }
        return counts;
    }

    private static Random fixedDraw(double value) {
        return new Random() {
            @Override
            public double nextDouble() {
                return value;
            }
        };
    }

    private static ScoredCandidate candidate(double score) {
        return new ScoredCandidate(Product.builder().id(UUID.randomUUID()).build(), score);
    }
}
