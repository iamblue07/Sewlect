package com.sewlect.catalog.dto;

import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.catalog.enums.WearSource;
import io.swagger.v3.oas.annotations.media.Schema;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record WearFactResponse(
        WearAttribute attribute,
        @Nullable String value,
        @Nullable WearSource source,
        @Schema(description = "The judge's confidence; null for RULE, KEYWORD and MANUAL values")
        @Nullable Double confidence,
        @Schema(description = "The values allowed for this product's garment role")
        List<String> options
) {
}
