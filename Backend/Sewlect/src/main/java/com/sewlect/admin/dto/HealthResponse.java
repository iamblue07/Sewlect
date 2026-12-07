package com.sewlect.admin.dto;

import org.jspecify.annotations.Nullable;

public record HealthResponse(
        boolean redisUp,
        @Nullable Long databaseSizeBytes
) {
}
