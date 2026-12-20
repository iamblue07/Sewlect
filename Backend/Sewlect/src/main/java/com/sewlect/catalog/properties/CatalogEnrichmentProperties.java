package com.sewlect.catalog.properties;

import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "catalog.enrichment")
public record CatalogEnrichmentProperties(
        boolean limitEnabled,
        @PositiveOrZero int maxItems,
        boolean batchEnabled,
        @Positive int logEvery
) {
}
