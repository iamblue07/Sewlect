package com.sewlect.common.job.dto;

import com.sewlect.common.job.domain.JobItemError;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.AdminJobStatus;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public record AdminJobResponse(
        UUID id,
        String type,
        String conflictGroup,
        AdminJobStatus status,
        JobParameters parameters,
        long total,
        long processed,
        long failed,
        int attempt,
        @Nullable UUID startedBy,
        boolean cancelRequested,
        List<JobItemError> recentErrors,
        Map<String, Long> summary,
        @Nullable String errorMessage,
        Instant createdAt,
        @Nullable Instant startedAt,
        @Nullable Instant lastProgressAt,
        @Nullable Instant finishedAt,
        @Nullable Double itemsPerMinute,
        @Nullable Instant estimatedFinishAt
) {
}
