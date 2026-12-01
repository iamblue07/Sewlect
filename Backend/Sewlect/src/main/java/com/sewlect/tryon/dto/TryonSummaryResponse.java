package com.sewlect.tryon.dto;

import com.sewlect.tryon.enums.TryonRequestStatus;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record TryonSummaryResponse(
        UUID id,
        @Nullable UUID outfitId,
        TryonRequestStatus status,
        @Nullable String resultImageUrl,
        Instant createdAt,
        @Nullable Instant completedAt
) {
}
