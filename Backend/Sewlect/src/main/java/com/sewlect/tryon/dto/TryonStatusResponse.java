package com.sewlect.tryon.dto;

import com.sewlect.tryon.enums.TryonRequestStatus;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record TryonStatusResponse(
        UUID id,
        TryonRequestStatus status,
        @Nullable String resultImageUrl,
        @Nullable String errorMessage,
        int totalSteps,
        int completedSteps,
        @Nullable UUID currentProductId
) {
}
