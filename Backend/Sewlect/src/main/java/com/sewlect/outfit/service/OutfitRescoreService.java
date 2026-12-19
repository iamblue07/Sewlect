package com.sewlect.outfit.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.outfit.domain.RescoreOutcome;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.entity.OutfitItem;
import com.sewlect.outfit.repository.OutfitItemRepository;
import com.sewlect.outfit.repository.OutfitRepository;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
@AllArgsConstructor
public class OutfitRescoreService {

    private static final UUID BEFORE_FIRST = new UUID(0L, 0L);

    private final OutfitRepository outfitRepository;
    private final OutfitItemRepository outfitItemRepository;
    private final OutfitCompatibilityScorer scorer;

    @Transactional(readOnly = true)
    public long countPending() {
        return outfitRepository.countScoredBeforeVersion(OutfitCompatibilityScorer.SCORE_VERSION);
    }

    @Transactional(readOnly = true)
    public List<UUID> findPendingAfter(@Nullable UUID after, int limit) {
        return outfitRepository.findIdsScoredBeforeVersion(OutfitCompatibilityScorer.SCORE_VERSION,
                after != null ? after : BEFORE_FIRST, limit);
    }

    @Transactional
    public RescoreOutcome rescore(List<UUID> outfitIds) {
        Map<UUID, List<Product>> productsByOutfit = new HashMap<>();
        for (OutfitItem item : outfitItemRepository.findByOutfitIdIn(outfitIds)) {
            productsByOutfit.computeIfAbsent(item.getOutfit().getId(), ignored -> new ArrayList<>())
                    .add(item.getProduct());
        }
        List<UUID> rescored = new ArrayList<>();
        int skipped = 0;
        for (Outfit outfit : outfitRepository.findAllById(outfitIds)) {
            List<Product> products = productsByOutfit.getOrDefault(outfit.getId(), List.of());
            if (products.size() < 2 || products.stream().anyMatch(product -> product.getWearProfiledAt() == null)) {
                skipped++;
                continue;
            }
            outfit.applyScore(scorer.score(products), OutfitCompatibilityScorer.SCORE_VERSION);
            rescored.add(outfit.getId());
        }
        return new RescoreOutcome(rescored, skipped);
    }
}
