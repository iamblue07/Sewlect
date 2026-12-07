package com.sewlect.catalog.dto;

import com.sewlect.common.taxonomy.enums.GarmentRole;
import org.jspecify.annotations.Nullable;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public record AuditProductSnapshot(
        UUID productId,
        @Nullable String name,
        @Nullable String imageUrl,
        @Nullable String description,
        @Nullable BigDecimal basePrice,
        @Nullable String currency,
        @Nullable GarmentRole garmentRole,
        boolean retired,
        @Nullable String gender,
        @Nullable String articleType,
        @Nullable String baseColour,
        @Nullable String usage,
        @Nullable Instant auditedAt
) {
}
