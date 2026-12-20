package com.sewlect.stylist.properties;

import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "stylist.executor")
public record StylistExecutorProperties(
        @Positive int corePoolSize,
        @Positive int maxPoolSize,
        @PositiveOrZero int queueCapacity
) {
}
