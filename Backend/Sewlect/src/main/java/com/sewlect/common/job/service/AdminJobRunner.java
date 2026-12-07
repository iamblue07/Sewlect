package com.sewlect.common.job.service;

import com.sewlect.common.exception.ProviderAccountException;
import com.sewlect.common.job.entity.AdminJob;
import com.sewlect.common.job.enums.AdminJobStatus;
import com.sewlect.common.job.properties.AdminJobProperties;
import com.sewlect.common.job.support.AdminJobJsonCodec;
import com.sewlect.common.job.support.JobHandlerRegistry;
import com.sewlect.common.job.support.PersistentJobContext;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.TaskScheduler;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.time.Clock;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor
public class AdminJobRunner {

    private static final int MAX_ERROR_MESSAGE_LENGTH = 500;

    private final AdminJobPersistenceService persistenceService;
    private final JobHandlerRegistry handlerRegistry;
    private final AdminJobJsonCodec codec;
    private final TaskScheduler taskScheduler;
    private final AdminJobProperties properties;
    private final Clock clock;

    public void run(UUID jobId) {
        try {
            execute(jobId);
        } catch (RuntimeException e) {
            log.error("Admin job {} could not be run", jobId, e);
        }
    }

    private void execute(UUID jobId) {
        if (!persistenceService.markRunning(jobId)) {
            log.info("Admin job {} was no longer queued; skipping", jobId);
            return;
        }
        AdminJob job = persistenceService.get(jobId);
        JobHandler handler = handlerRegistry.get(job.getType());
        PersistentJobContext context = new PersistentJobContext(job, codec.decodeParameters(job.getParameters()),
                codec, persistenceService, taskScheduler, properties.heartbeatInterval(), clock);

        log.info("Admin job {} ({}) started, attempt {}", jobId, job.getType(), job.getAttempt());
        try {
            handler.run(context);
        } catch (RuntimeException e) {
            logFailure(job, e);
            flush(context);
            persistenceService.finish(jobId, AdminJobStatus.IN_PROGRESS, AdminJobStatus.FAILED,
                    StringUtils.truncate(String.valueOf(e.getMessage()), MAX_ERROR_MESSAGE_LENGTH));
            return;
        }

        flush(context);
        if (context.isLost()) {
            log.warn("Admin job {} ({}) lost its claim; leaving its status to the sweeper", jobId, job.getType());
            return;
        }
        boolean cancelled = persistenceService.isCancelRequested(jobId);
        AdminJobStatus target = cancelled ? AdminJobStatus.CANCELLED : AdminJobStatus.SUCCEEDED;
        persistenceService.finish(jobId, AdminJobStatus.IN_PROGRESS, target, null);
        log.info("Admin job {} ({}) {}: {} processed, {} failed in this attempt",
                jobId, job.getType(), target, context.processed(), context.failed());
    }

    private void logFailure(AdminJob job, RuntimeException e) {
        if (e instanceof ProviderAccountException refusal) {
            log.warn("Admin job {} ({}) stopped: provider={} status={} reason={}", job.getId(), job.getType(),
                    refusal.getProvider(), refusal.getStatusCode(), refusal.getReason());
            return;
        }
        log.error("Admin job {} ({}) failed", job.getId(), job.getType(), e);
    }

    private void flush(PersistentJobContext context) {
        try {
            context.reportProgress(0, 0);
        } catch (RuntimeException e) {
            log.warn("Admin job {} could not save its final progress: {}", context.jobId(), e.getMessage());
        }
    }
}
