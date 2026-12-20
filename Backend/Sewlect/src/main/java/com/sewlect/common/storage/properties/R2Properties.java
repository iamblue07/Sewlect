package com.sewlect.common.storage.properties;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;
import java.time.Duration;

@Validated
@ConfigurationProperties(prefix = "r2")
public record R2Properties(
        @NotBlank String endpoint,
        @NotBlank String accessKeyId,
        @NotBlank String secretAccessKey,
        @NotBlank String bucket,
        @NotNull @Valid Retry retry,
        @NotNull Duration uploadUrlTtl,
        @NotNull Duration downloadUrlTtl
) {

    public record Retry(
            @Positive int maxAttempts,
            @NotNull Duration initialBackoff
    ) {
    }
}