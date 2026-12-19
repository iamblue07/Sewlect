package com.sewlect.outfit.domain;

import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.enums.PromptSearchBasis;
import com.sewlect.outfit.enums.RelaxableRule;

import java.util.List;
import java.util.UUID;

public record PromptSearchResult(
        UUID queryId,
        PromptSearchBasis basis,
        List<Outfit> outfits,
        List<RelaxableRule> relaxedRules
) {

    public PromptSearchResult {
        relaxedRules = List.copyOf(relaxedRules);
    }
}
