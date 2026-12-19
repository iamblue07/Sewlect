package com.sewlect.outfit.engine;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.outfit.rules.OutfitRules;
import com.sewlect.outfit.rules.SlotConstraints;
import com.sewlect.outfit.service.OutfitCompatibilityScorer;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.Random;

final class SlotPicker {

    private final AssemblyRequest request;
    private final SlotCandidateCache candidates;
    private final OutfitRules rules;
    private final OutfitCompatibilityScorer scorer;
    private final AssemblyCounters counters;
    private final PickingSettings settings;
    private final Random random;

    SlotPicker(AssemblyRequest request, SlotCandidateCache candidates, OutfitRules rules,
               OutfitCompatibilityScorer scorer, AssemblyCounters counters, PickingSettings settings, Random random) {
        this.request = request;
        this.candidates = candidates;
        this.rules = rules;
        this.scorer = scorer;
        this.counters = counters;
        this.settings = settings;
        this.random = random;
    }

    Optional<Product> pick(GarmentRole role, List<Product> chosen, float[] reference) {
        SlotConstraints constraints = rules.allowedFor(role, chosen, request.relaxedRules());
        List<Product> found = candidates.find(constraints, chosen, reference);
        if (found.isEmpty()) {
            counters.emptySlotQuery();
            return Optional.empty();
        }
        List<ScoredCandidate> scored = new ArrayList<>(found.size());
        for (Product candidate : found) {
            scored.add(new ScoredCandidate(candidate, score(chosen, candidate, reference)));
        }
        return WeightedPicker.pick(scored, settings.topK(), settings.temperature(), random)
                .map(ScoredCandidate::product);
    }

    private double score(List<Product> chosen, Product candidate, float[] reference) {
        if (chosen.isEmpty()) {
            return (scorer.similarity(reference, candidate.getTextEmbedding()) + 1.0) / 2.0;
        }
        List<Product> trial = new ArrayList<>(chosen);
        trial.add(candidate);
        return scorer.finalScore(trial);
    }

    record PickingSettings(int candidatesPerSlot, int topK, double temperature) {
    }
}
