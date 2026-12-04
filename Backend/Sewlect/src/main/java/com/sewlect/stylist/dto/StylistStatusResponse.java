package com.sewlect.stylist.dto;

import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record StylistStatusResponse(
        @Nullable Instant pausedUntil
) {
}
