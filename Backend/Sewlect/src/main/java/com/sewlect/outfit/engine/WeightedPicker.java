package com.sewlect.outfit.engine;

import java.util.Comparator;
import java.util.List;
import java.util.Optional;
import java.util.Random;

final class WeightedPicker {

    private WeightedPicker() {
    }

    static Optional<ScoredCandidate> pick(List<ScoredCandidate> candidates, int topK, double temperature,
                                          Random random) {
        List<ScoredCandidate> best = candidates.stream()
                .sorted(Comparator.comparingDouble(ScoredCandidate::score).reversed())
                .limit(topK)
                .toList();
        if (best.isEmpty()) {
            return Optional.empty();
        }
        double top = best.getFirst().score();
        double[] weights = new double[best.size()];
        double total = 0.0;
        for (int i = 0; i < best.size(); i++) {
            weights[i] = Math.exp((best.get(i).score() - top) / temperature);
            total += weights[i];
        }
        double draw = random.nextDouble() * total;
        for (int i = 0; i < best.size(); i++) {
            draw -= weights[i];
            if (draw < 0) {
                return Optional.of(best.get(i));
            }
        }
        return Optional.of(best.getLast());
    }
}
