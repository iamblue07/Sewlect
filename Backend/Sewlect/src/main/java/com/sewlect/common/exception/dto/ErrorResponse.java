package com.sewlect.common.exception.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import org.jspecify.annotations.Nullable;


import java.time.Instant;
import java.util.Map;

public record ErrorResponse (
    Instant timestamp,
    int status,
    String error,
    String message,
    String path,
    @Nullable String correlationId,
    @Nullable Map<String, String> fieldErrors,
    @Schema(description = "A stable machine-readable code for errors the app handles specially, such as "
            + "OUTFIT_RULE_VIOLATION; null for the rest")
    @Nullable String code
) {}
