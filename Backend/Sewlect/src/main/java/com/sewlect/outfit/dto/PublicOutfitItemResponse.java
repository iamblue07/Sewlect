package com.sewlect.outfit.dto;

import com.sewlect.common.taxonomy.enums.GarmentRole;
import org.jspecify.annotations.Nullable;

import java.math.BigDecimal;
import java.util.UUID;

public record PublicOutfitItemResponse(
        UUID productId,
        @Nullable String productDisplayName,
        @Nullable String imageUrl,
        BigDecimal basePrice,
        GarmentRole slot,
        boolean available
) {
}
