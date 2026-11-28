package com.sewlect.catalog.dto;

import com.sewlect.common.taxonomy.enums.GarmentRole;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

public record ProductDetailResponse(
        UUID productId,
        String productDisplayName,
        String imageUrl,
        BigDecimal basePrice,
        String currency,
        GarmentRole garmentRole,
        String articleType,
        String gender,
        String baseColour,
        String primaryColor,
        String secondaryColor,
        String fit,
        String silhouette,
        String pattern,
        String materialGuess,
        String formality,
        String occasion,
        String season,
        String usage,
        String description,
        List<ProductStyleTagResponse> styleTags
) {
}
