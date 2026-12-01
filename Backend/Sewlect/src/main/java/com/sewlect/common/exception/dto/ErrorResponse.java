package com.sewlect.common.exception.dto;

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
    @Nullable Map<String, String> fieldErrors
) {}
