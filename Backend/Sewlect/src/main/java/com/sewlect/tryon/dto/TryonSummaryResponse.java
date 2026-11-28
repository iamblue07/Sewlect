package com.sewlect.tryon.dto;

import com.sewlect.tryon.enums.TryonRequestStatus;

import java.time.LocalDateTime;
import java.util.UUID;

public record TryonSummaryResponse(
        UUID id,
        UUID outfitId,
        TryonRequestStatus status,
        String resultImageUrl,
        LocalDateTime createdAt,
        LocalDateTime completedAt
) {
}
