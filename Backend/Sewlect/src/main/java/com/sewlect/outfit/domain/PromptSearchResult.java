package com.sewlect.outfit.domain;

import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.enums.PromptSearchBasis;

import java.util.List;
import java.util.UUID;

public record PromptSearchResult(
        UUID queryId,
        PromptSearchBasis basis,
        List<Outfit> outfits
) {
}
