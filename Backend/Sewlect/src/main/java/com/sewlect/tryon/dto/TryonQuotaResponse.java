package com.sewlect.tryon.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record TryonQuotaResponse(
        int limit,
        int remaining,
        @Nullable Instant resetsAt,
        @Schema(description = "True only for a USER account whose one free render is still unused. PREMIUM and "
                + "ADMIN accounts render without it; a USER account without it can't start a new render.")
        boolean freeTryonAvailable
) {
}
