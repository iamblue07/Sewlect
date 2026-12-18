package com.sewlect.catalog.properties;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "catalog.wear-profile")
public record CatalogWearProfileProperties(
        @Positive @Max(16) int concurrency,
        @Positive @Max(500) int chunkSize
) {
}
