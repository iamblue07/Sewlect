package com.sewlect.common.job.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record JobItemError(
        @Nullable String subjectId,
        String message,
        Instant occurredAt
) {
}
