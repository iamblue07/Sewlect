package com.sewlect.common.ai.domain;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import org.jspecify.annotations.Nullable;

import java.util.Map;

@JsonIgnoreProperties(ignoreUnknown = true)
public record DecisionAnswer(
        String type,
        @Nullable Double noul,
        @Nullable String choice,
        @Nullable Double confidence,
        @Nullable Map<String, Double> probabilities
) {
}
