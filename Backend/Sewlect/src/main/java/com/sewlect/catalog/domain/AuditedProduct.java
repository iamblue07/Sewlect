package com.sewlect.catalog.domain;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.AuditAttribute;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record AuditedProduct(
        UUID id,
        String description,
        @Nullable String name,
        @Nullable String gender,
        @Nullable String articleType,
        @Nullable String baseColour,
        @Nullable String usage
) {

    public static AuditedProduct of(Product product) {
        return new AuditedProduct(product.getId(), product.getDescription(), product.getProductDisplayName(),
                product.getGender(), product.getArticleType(), product.getBaseColour(), product.getUsage());
    }

    public @Nullable String value(AuditAttribute attribute) {
        return switch (attribute) {
            case GENDER -> gender;
            case ARTICLE_TYPE -> articleType;
            case BASE_COLOUR -> baseColour;
            case USAGE -> usage;
        };
    }
}
