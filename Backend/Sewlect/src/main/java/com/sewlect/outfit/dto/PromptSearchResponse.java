package com.sewlect.outfit.dto;

import com.sewlect.outfit.enums.RelaxableRule;
import io.swagger.v3.oas.annotations.media.Schema;

import java.util.List;

public record PromptSearchResponse(
        List<OutfitResponse> outfits,
        boolean fallback,
        @Schema(description = "The compatibility rules the search was asked to bend (WARMTH, FORMALITY). Empty unless "
                + "the results answer the request itself and it explicitly asked to mix warmth or formality")
        List<RelaxableRule> relaxedRules
) {
}
