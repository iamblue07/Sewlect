package com.sewlect.common.job.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Positive;
import org.jspecify.annotations.Nullable;

import java.util.Map;

public record StartJobRequest(
        @NotBlank String type,
        @Nullable @Positive Integer limit,
        @Nullable String model,
        @Nullable Map<String, Double> thresholds,
        @Nullable Double minConfidence,
        @Nullable Boolean reaudit,
        @Nullable Double maxScore
) {
}
