package com.sewlect.common.job.support;

import com.sewlect.common.job.domain.JobItemError;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.entity.AdminJob;
import com.sewlect.common.job.service.AdminJobPersistenceService;
import com.sewlect.common.job.service.JobContext;
import org.jspecify.annotations.Nullable;
import org.springframework.scheduling.TaskScheduler;

import java.time.Clock;
import java.time.Duration;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Deque;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ScheduledFuture;
import java.util.function.Supplier;

public class PersistentJobContext implements JobContext {

    public static final int RECENT_ERROR_LIMIT = 20;

    private final AdminJob job;
    private final JobParameters parameters;
    private final AdminJobPersistenceService persistenceService;
    private final TaskScheduler taskScheduler;
    private final Duration heartbeatInterval;
    private final Clock clock;
    private final Deque<JobItemError> recentErrors;
    private final Map<String, Long> summary;

    private long processed;
    private long failed;
    private @Nullable String checkpoint;
    private volatile boolean lost;

    public PersistentJobContext(AdminJob job, JobParameters parameters, AdminJobJsonCodec codec,
                                AdminJobPersistenceService persistenceService, TaskScheduler taskScheduler,
                                Duration heartbeatInterval, Clock clock) {
        this.job = job;
        this.parameters = parameters;
        this.persistenceService = persistenceService;
        this.taskScheduler = taskScheduler;
        this.heartbeatInterval = heartbeatInterval;
        this.clock = clock;
        this.recentErrors = new ArrayDeque<>(codec.decodeErrors(job.getRecentErrors()));
        this.summary = new LinkedHashMap<>(codec.decodeSummary(job.getSummary()));
        this.processed = job.getProcessed();
        this.failed = 0;
        this.checkpoint = job.getCheckpoint();
    }

    @Override
    public UUID jobId() {
        return job.getId();
    }

    @Override
    public @Nullable UUID startedBy() {
        return job.getStartedBy();
    }

    @Override
    public JobParameters parameters() {
        return parameters;
    }

    @Override
    public int attempt() {
        return job.getAttempt();
    }

    @Override
    public long total() {
        return job.getTotal();
    }

    @Override
    public long processed() {
        return processed;
    }

    public long failed() {
        return failed;
    }

    @Override
    public Optional<String> checkpoint() {
        return Optional.ofNullable(checkpoint);
    }

    @Override
    public void saveCheckpoint(String checkpoint) {
        this.checkpoint = checkpoint;
    }

    @Override
    public void recordItemError(@Nullable String subjectId, String message) {
        if (recentErrors.size() >= RECENT_ERROR_LIMIT) {
            recentErrors.removeFirst();
        }
        recentErrors.addLast(new JobItemError(subjectId, message, clock.instant()));
    }

    @Override
    public void incrementSummary(String key, long delta) {
        summary.merge(key, delta, Long::sum);
    }

    @Override
    public void reportProgress(long processedDelta, long failedDelta) {
        processed += processedDelta;
        failed += failedDelta;
        if (!persistenceService.saveProgress(jobId(), processed, failed, checkpoint,
                new ArrayList<>(recentErrors), summary)) {
            lost = true;
        }
    }

    @Override
    public boolean cancelRequested() {
        return lost || persistenceService.isCancelRequested(jobId());
    }

    @Override
    public <T> T callLongStep(Supplier<T> step) {
        ScheduledFuture<?> heartbeat = taskScheduler.scheduleAtFixedRate(() -> {
            if (!persistenceService.touch(jobId())) {
                lost = true;
            }
        }, clock.instant().plus(heartbeatInterval), heartbeatInterval);
        try {
            return step.get();
        } finally {
            heartbeat.cancel(false);
        }
    }

    public boolean isLost() {
        return lost;
    }
}
