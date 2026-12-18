package com.sewlect.catalog.dto;

import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentLength;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.LayerType;
import com.sewlect.common.taxonomy.enums.PatternLevel;
import com.sewlect.common.taxonomy.enums.Tradition;
import com.sewlect.common.taxonomy.enums.Warmth;
import io.swagger.v3.oas.annotations.media.Schema;
import org.jspecify.annotations.Nullable;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

public record ProductDetailResponse(
        UUID productId,
        @Nullable String productDisplayName,
        @Nullable String imageUrl,
        @Nullable BigDecimal basePrice,
        @Nullable String currency,
        @Nullable GarmentRole garmentRole,
        @Nullable String articleType,
        @Nullable String gender,
        @Nullable String baseColour,
        @Nullable String primaryColor,
        @Nullable String secondaryColor,
        @Nullable String fit,
        @Nullable String silhouette,
        @Nullable String pattern,
        @Nullable String materialGuess,
        @Nullable String formality,
        @Nullable String occasion,
        @Nullable String season,
        @Nullable String usage,
        @Nullable String description,
        List<ProductStyleTagResponse> styleTags,
        boolean available,
        @Schema(description = "The weather the item is made for; null while the product is not wear-profiled")
        @Nullable Warmth warmth,
        @Schema(description = "How formal the item is; null while the product is not wear-profiled")
        @Nullable FormalityLevel formalityLevel,
        @Schema(description = "Western, ethnic or both; null while the product is not wear-profiled")
        @Nullable Tradition tradition,
        @Schema(description = "How strongly patterned the item is; null while the product is not wear-profiled")
        @Nullable PatternLevel patternLevel,
        @Schema(description = "How a top or outerwear piece layers; null for other roles or while the product is not "
                + "wear-profiled")
        @Nullable LayerType layerType,
        @Schema(description = "Where a bottom or full-body piece ends; null for other roles or while the product is "
                + "not wear-profiled")
        @Nullable GarmentLength garmentLength
) {
}
