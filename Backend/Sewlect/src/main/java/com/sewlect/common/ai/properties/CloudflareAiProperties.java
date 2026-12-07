package com.sewlect.common.ai.properties;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

import java.time.Duration;

@Validated
@ConfigurationProperties(prefix = "cloudflare.ai")
public record CloudflareAiProperties(
        @NotBlank String baseUrl,
        @NotNull String accountId,
        @NotNull String apiToken,
        @NotNull Duration connectTimeout,
        @NotNull Duration readTimeout,
        @PositiveOrZero int maxRetries,
        @NotNull Duration retryBackoff,
        @NotNull Duration maxRetryAfter
) {

    public boolean configured() {
        return !accountId.isBlank() && !apiToken.isBlank();
    }
}
