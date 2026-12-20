package com.sewlect.catalog.properties;

import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "catalog.import")
public record CatalogImportProperties(
        boolean enabled,
        String stylesCsvPath,
        String imagesCsvPath,
        @Positive int batchSize,
        @Positive int maxStockQuantity
) {
}
