package com.sewlect.tryon.properties;

import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "tryon.history")
public record TryonHistoryProperties(
        @Positive int defaultPageSize,
        @Positive int maxPageSize
) {
}
