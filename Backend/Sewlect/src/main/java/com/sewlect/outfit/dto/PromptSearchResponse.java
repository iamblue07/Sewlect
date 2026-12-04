package com.sewlect.outfit.dto;

import java.util.List;

public record PromptSearchResponse(
        List<OutfitResponse> outfits,
        boolean fallback
) {
}
