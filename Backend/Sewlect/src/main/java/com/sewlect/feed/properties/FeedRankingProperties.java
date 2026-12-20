package com.sewlect.feed.properties;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

import java.math.BigDecimal;

@Validated
@ConfigurationProperties(prefix = "feed.ranking")
public record FeedRankingProperties(
        @NotNull @DecimalMin("0") @DecimalMax("1") BigDecimal personalizationWeight,
        @NotNull @DecimalMin("0") @DecimalMax("1") BigDecimal styleWeight,
        @NotNull @DecimalMin("0") @DecimalMax("1") BigDecimal budgetWeight
) {
}
