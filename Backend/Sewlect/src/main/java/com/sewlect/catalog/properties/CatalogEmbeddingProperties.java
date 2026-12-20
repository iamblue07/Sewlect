package com.sewlect.catalog.properties;

import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "catalog.embedding")
public record CatalogEmbeddingProperties(
        boolean batchEnabled,
        @PositiveOrZero int maxItems,
        boolean limitEnabled,
        @Positive int chunkSize,
        @Positive int remoteChunkSize
) {
}
