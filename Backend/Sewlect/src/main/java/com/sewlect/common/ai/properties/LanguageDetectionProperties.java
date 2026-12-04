package com.sewlect.common.ai.properties;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

import java.util.List;

@Validated
@ConfigurationProperties(prefix = "common.ai.language")
public record LanguageDetectionProperties(
        @NotEmpty List<String> supportedLanguages,
        @DecimalMin("0.0") @DecimalMax("0.99") double minimumRelativeDistance,
        @PositiveOrZero int minimumLetters
) {
}
