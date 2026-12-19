package com.sewlect.outfit.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.exception.ExternalServiceException;
import com.sewlect.outfit.domain.SlotEditTarget;
import com.sewlect.outfit.dto.AlternativeCandidateResponse;
import com.sewlect.outfit.engine.CompatibleSlotSearch;
import com.sewlect.outfit.properties.OutfitRefinementProperties;
import com.sewlect.outfit.rules.OutfitRules;
import com.sewlect.outfit.support.AlternativeCandidateRanker;
import com.sewlect.outfit.support.SlotPriceCeilingResolver;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;
import java.util.Set;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor
@EnableConfigurationProperties(OutfitRefinementProperties.class)
public class PromptRefinementService {

    private final PromptExtractionService promptExtractionService;
    private final PromptQueryEmbeddingService promptQueryEmbeddingService;
    private final CompatibleSlotSearch compatibleSlotSearch;
    private final OutfitRules outfitRules;
    private final SlotPriceCeilingResolver slotPriceCeilingResolver;
    private final AlternativeCandidateRanker alternativeCandidateRanker;
    private final OutfitRefinementProperties properties;

    public List<AlternativeCandidateResponse> refine(SlotEditTarget target, UUID userId, String rawPrompt) {
        String slotDescription = slotDescriptionFor(rawPrompt, target);
        BigDecimal priceCeiling = slotPriceCeilingResolver.resolve(target, userId);
        float[] reference = promptQueryEmbeddingService.embed(slotDescription).toFloatArray();
        Set<UUID> excluded = target.hasCurrent() ? Set.of(target.currentProduct().getId()) : Set.of();

        List<Product> candidates = compatibleSlotSearch.find(
                outfitRules.allowedFor(target.role(), target.otherProducts(), Set.of()), target.eligibleGenders(),
                priceCeiling, null, reference, excluded, properties.candidateLimit());
        return alternativeCandidateRanker.rank(target.otherProducts(), candidates);
    }

    private String slotDescriptionFor(String rawPrompt, SlotEditTarget target) {
        try {
            return promptExtractionService.extractSingleSlot(rawPrompt, target.role());
        } catch (ExternalServiceException e) {
            log.warn("Single-slot extraction for role {} failed; searching with the user's text instead: {}",
                    target.role(), e.getMessage());
            return rawPrompt;
        }
    }
}
