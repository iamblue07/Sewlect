package com.sewlect.tryon.dto;

import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record TryonQuotaResponse(
        int limit,
        int remaining,
        @Nullable Instant resetsAt
) {
}
