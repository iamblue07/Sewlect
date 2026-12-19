package com.sewlect.catalog.dto;

import com.sewlect.common.taxonomy.enums.GarmentRole;
import io.swagger.v3.oas.annotations.media.Schema;
import org.jspecify.annotations.Nullable;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

public record AdminWearProfileResponse(
        UUID productId,
        @Nullable String name,
        @Nullable String articleType,
        @Nullable GarmentRole garmentRole,
        @Schema(description = "When the wear-profile job last profiled the product; null until it has been profiled")
        @Nullable LocalDateTime profiledAt,
        @Schema(description = "One entry per wear attribute that applies to the garment role")
        List<WearFactResponse> facts
) {
}
