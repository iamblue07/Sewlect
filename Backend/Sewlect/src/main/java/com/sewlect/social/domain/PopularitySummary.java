package com.sewlect.social.domain;

import org.jspecify.annotations.Nullable;

import java.time.LocalDateTime;

public record PopularitySummary(
        long popularOutfits,
        @Nullable LocalDateTime refreshedAt
) {
}
