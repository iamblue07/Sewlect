package com.sewlect.common.job.support;

import com.sewlect.common.job.domain.JobAvailability;
import com.sewlect.common.job.dto.AdminJobResponse;
import com.sewlect.common.job.dto.JobTypeResponse;
import com.sewlect.common.job.entity.AdminJob;
import com.sewlect.common.job.enums.AdminJobStatus;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobHandler;
import com.sewlect.common.time.support.UtcInstants;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDateTime;

@Component
@AllArgsConstructor
public class AdminJobResponseAssembler {

    private static final double MILLIS_PER_MINUTE = 60_000.0;

    private final AdminJobJsonCodec codec;

    public AdminJobResponse toResponse(AdminJob job) {
        Double itemsPerMinute = itemsPerMinute(job);
        return new AdminJobResponse(
                job.getId(),
                job.getType(),
                job.getConflictGroup(),
                job.getStatus(),
                codec.decodeParameters(job.getParameters()),
                job.getTotal(),
                job.getProcessed(),
                job.getFailed(),
                job.getAttempt(),
                job.getStartedBy(),
                job.isCancelRequested(),
                codec.decodeErrors(job.getRecentErrors()),
                codec.decodeSummary(job.getSummary()),
                job.getErrorMessage(),
                UtcInstants.fromUtc(job.getCreatedAt()),
                UtcInstants.fromUtc(job.getStartedAt()),
                UtcInstants.fromUtc(job.getLastProgressAt()),
                UtcInstants.fromUtc(job.getFinishedAt()),
                itemsPerMinute,
                estimatedFinishAt(job, itemsPerMinute));
    }

    public JobTypeResponse toTypeResponse(JobHandler handler) {
        JobAvailability availability = handler.availability();
        return new JobTypeResponse(handler.type(), handler.labelKey(), handler.conflictGroup(),
                handler.acceptedParameters().stream().map(JobParameter::fieldName).sorted().toList(),
                availability.available(), availability.reason());
    }

    private static @Nullable Double itemsPerMinute(AdminJob job) {
        LocalDateTime startedAt = job.getStartedAt();
        LocalDateTime lastProgressAt = job.getLastProgressAt();
        if (startedAt == null || lastProgressAt == null) {
            return null;
        }
        long handled = job.getProcessed() - job.getProcessedAtAttemptStart() + job.getFailed();
        long elapsedMillis = Duration.between(startedAt, lastProgressAt).toMillis();
        if (handled <= 0 || elapsedMillis <= 0) {
            return null;
        }
        return handled / (elapsedMillis / MILLIS_PER_MINUTE);
    }

    private static @Nullable Instant estimatedFinishAt(AdminJob job, @Nullable Double itemsPerMinute) {
        if (itemsPerMinute == null || !AdminJobStatus.IN_PROGRESS.contains(job.getStatus())) {
            return null;
        }
        long remaining = Math.max(0, job.getTotal() - job.getProcessed());
        long remainingMillis = Math.round(remaining / itemsPerMinute * MILLIS_PER_MINUTE);
        return UtcInstants.fromUtc(job.getLastProgressAt()).plusMillis(remainingMillis);
    }
}
