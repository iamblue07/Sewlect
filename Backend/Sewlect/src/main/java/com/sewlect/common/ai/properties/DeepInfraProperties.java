package com.sewlect.common.ai.properties;

import com.sewlect.common.ai.domain.DecisionModelLimits;
import jakarta.validation.Valid;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.context.properties.bind.Name;
import org.springframework.validation.annotation.Validated;

import java.time.Duration;
import java.util.Map;

@Validated
@ConfigurationProperties(prefix = "deepinfra")
public record DeepInfraProperties(
        @NotBlank String baseUrl,
        @NotNull String apiKey,
        @NotBlank String embeddingModel,
        @NotBlank String chatModel,
        @NotBlank String guardModel,
        @NotBlank @Pattern(regexp = "low|medium|high") String reasoningEffort,
        @NotNull Duration timeout,
        @NotNull Duration guardTimeout,
        @PositiveOrZero int maxRetries,
        @NotBlank String decisionsUrl,
        @PositiveOrZero @Max(2) int decisionMaxRetries,
        @NotNull Duration decisionRetryBackoff,
        @NotNull Duration decisionMaxRetryAfter,
        @NotNull Duration decisionConnectTimeout,
        @Positive int guardMaxTokens,
        @DecimalMin("0") @DecimalMax("2") double guardTemperature,
        @NotNull @Valid DecisionLimits decisionLimits
) {

    public record DecisionLimits(
            @Name("default") @NotNull @Valid DecisionModelLimits fallback,
            Map<String, @Valid DecisionModelLimits> models
    ) {

        public DecisionLimits {
            models = models == null ? Map.of() : Map.copyOf(models);
        }

        public DecisionModelLimits of(String model) {
            return models.getOrDefault(model, fallback);
        }
    }

    public boolean configured() {
        return !apiKey.isBlank();
    }
}
