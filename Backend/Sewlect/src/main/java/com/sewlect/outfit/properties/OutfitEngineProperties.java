package com.sewlect.outfit.properties;

import jakarta.validation.Valid;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

import java.time.ZoneId;
import java.util.Collections;
import java.util.List;

@Validated
@ConfigurationProperties(prefix = "outfit.engine")
public record OutfitEngineProperties(
        @DecimalMin("0") @DecimalMax("1") double topBottomProbability,
        @Valid @NotNull Outerwear outerwear,
        @DecimalMin("0") @DecimalMax("1") double accessoryProbability,
        @Positive int candidatesPerSlot,
        @Positive int minDifferingPieces,
        @Valid @NotNull Feed feed,
        @Valid @NotNull Search search,
        @Valid @NotNull Season season
) {

    @AssertTrue(message = "the feed and search top-k must not exceed candidates-per-slot")
    public boolean isTopKWithinCandidates() {
        return feed == null || search == null
                || (feed.topK() <= candidatesPerSlot && search.topK() <= candidatesPerSlot);
    }

    public record Outerwear(
            @DecimalMin("0") @DecimalMax("1") double light,
            @DecimalMin("0") @DecimalMax("1") double medium,
            @DecimalMin("0") @DecimalMax("1") double heavy
    ) {
    }

    public record Feed(
            @Positive int topK,
            @DecimalMin(value = "0", inclusive = false) double temperature,
            @DecimalMin("0") @DecimalMax("1") double preferredStyleProbability,
            @Positive int recentWindow,
            @Positive int exposureWindow,
            @Positive int exposureMax
    ) {
    }

    public record Search(
            @Positive int topK,
            @DecimalMin(value = "0", inclusive = false) double temperature,
            @DecimalMin("0") @DecimalMax("1") double descriptionWeight
    ) {
    }

    public record Season(
            @NotNull ZoneId zone,
            @NotNull List<@Min(1) @Max(12) Integer> winterMonths,
            @NotNull List<@Min(1) @Max(12) Integer> summerMonths
    ) {

        @AssertTrue(message = "a month cannot be both a winter and a summer month")
        public boolean isMonthsDisjoint() {
            return winterMonths == null || summerMonths == null || Collections.disjoint(winterMonths, summerMonths);
        }
    }
}
