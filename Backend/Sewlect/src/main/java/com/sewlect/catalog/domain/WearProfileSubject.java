package com.sewlect.catalog.domain;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record WearProfileSubject(
        UUID id,
        String description,
        @Nullable String name,
        @Nullable String articleType,
        @Nullable String usage,
        GarmentRole garmentRole,
        @Nullable String formality,
        @Nullable String occasion,
        @Nullable String pattern,
        @Nullable String materialGuess
) {

    public static WearProfileSubject of(Product product) {
        return new WearProfileSubject(product.getId(), product.getDescription(), product.getProductDisplayName(),
                product.getArticleType(), product.getUsage(), product.getGarmentRole(), product.getFormality(),
                product.getOccasion(), product.getPattern(), product.getMaterialGuess());
    }
}
