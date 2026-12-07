package com.sewlect.common.ai.properties;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

import java.util.List;

@Validated
@ConfigurationProperties(prefix = "common.ai.models")
public record AiModelProperties(
        @NotEmpty List<@NotBlank String> chat,
        @NotEmpty List<@NotBlank String> classifier,
        @NotBlank String classifierDefault,
        @NotEmpty List<@NotBlank String> embedding
) {
}
