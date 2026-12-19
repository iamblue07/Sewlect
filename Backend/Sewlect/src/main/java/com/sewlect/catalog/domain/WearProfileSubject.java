package com.sewlect.catalog.domain;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import org.jspecify.annotations.Nullable;

import java.util.Map;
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
        @Nullable String materialGuess,
        Map<WearAttribute, WearValue> current
) {

    public WearProfileSubject {
        current = Map.copyOf(current);
    }

    public static WearProfileSubject of(Product product, Map<WearAttribute, WearValue> current) {
        return new WearProfileSubject(product.getId(), product.getDescription(), product.getProductDisplayName(),
                product.getArticleType(), product.getUsage(), product.getGarmentRole(), product.getFormality(),
                product.getOccasion(), product.getPattern(), product.getMaterialGuess(), current);
    }
}
