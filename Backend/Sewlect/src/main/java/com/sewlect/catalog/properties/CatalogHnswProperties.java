package com.sewlect.catalog.properties;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "catalog.embedding.hnsw")
public record CatalogHnswProperties(
        @Min(2) @Max(100) int m,
        @Min(4) @Max(1000) int efConstruction
) {
}
