package com.sewlect.tryon.dto;

import jakarta.validation.constraints.NotNull;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record TryonSubmitRequest(
        @NotNull
        UUID outfitId,

        @Nullable Boolean fresh
) {
}
