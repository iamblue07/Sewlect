package com.sewlect.outfit.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.ai.support.EmbeddingVectorCentroid;
import com.sewlect.outfit.domain.SlotEditTarget;
import com.sewlect.outfit.dto.AlternativeCandidateResponse;
import com.sewlect.outfit.engine.CompatibleSlotSearch;
import com.sewlect.outfit.properties.OutfitSwapProperties;
import com.sewlect.outfit.rules.OutfitRules;
import com.sewlect.outfit.support.AlternativeCandidateRanker;
import com.sewlect.outfit.support.SlotPriceCeilingResolver;
import lombok.AllArgsConstructor;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;
import java.util.Set;
import java.util.UUID;

@Service
@AllArgsConstructor
@EnableConfigurationProperties(OutfitSwapProperties.class)
public class GarmentAlternativesService {

    private final CompatibleSlotSearch compatibleSlotSearch;
    private final OutfitRules outfitRules;
    private final SlotPriceCeilingResolver slotPriceCeilingResolver;
    private final AlternativeCandidateRanker alternativeCandidateRanker;
    private final OutfitSwapProperties swapProperties;

    public List<AlternativeCandidateResponse> listAlternatives(SlotEditTarget target, UUID userId) {
        BigDecimal priceCeiling = slotPriceCeilingResolver.resolve(target, userId);
        return listAlternatives(target, priceCeiling, swapProperties.alternativeLimit());
    }

    public List<AlternativeCandidateResponse> listAlternatives(SlotEditTarget target, BigDecimal priceCeiling,
                                                               int limit) {
        float[] reference = EmbeddingVectorCentroid.compute(target.otherEmbeddings());
        Product current = target.hasCurrent() ? target.currentProduct() : null;
        List<Product> candidates = compatibleSlotSearch.find(
                outfitRules.allowedFor(target.role(), target.otherProducts(), Set.of()), target.eligibleGenders(),
                priceCeiling, current != null ? current.getArticleType() : null, reference,
                current != null ? Set.of(current.getId()) : Set.of(), limit);
        return alternativeCandidateRanker.rank(target.otherProducts(), candidates);
    }
}
