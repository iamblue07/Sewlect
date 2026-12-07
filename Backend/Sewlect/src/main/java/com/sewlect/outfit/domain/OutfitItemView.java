package com.sewlect.outfit.domain;

import com.sewlect.common.taxonomy.enums.GarmentRole;
import org.jspecify.annotations.Nullable;

import java.math.BigDecimal;
import java.util.UUID;

public record OutfitItemView(
        UUID itemId,
        UUID productId,
        @Nullable String productDisplayName,
        @Nullable String imageUrl,
        BigDecimal basePrice,
        GarmentRole slot,
        boolean removable,
        boolean available
) {
}