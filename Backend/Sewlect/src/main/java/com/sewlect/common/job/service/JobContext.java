package com.sewlect.common.job.service;

import com.sewlect.common.job.domain.JobParameters;
import org.jspecify.annotations.Nullable;

import java.util.Optional;
import java.util.UUID;
import java.util.function.Supplier;

public interface JobContext {

    UUID jobId();

    @Nullable UUID startedBy();

    JobParameters parameters();

    int attempt();

    long total();

    long processed();

    default long remaining() {
        return Math.max(0, total() - processed());
    }

    Optional<String> checkpoint();

    void saveCheckpoint(String checkpoint);

    void recordItemError(@Nullable String subjectId, String message);

    void incrementSummary(String key, long delta);

    void reportProgress(long processedDelta, long failedDelta);

    boolean cancelRequested();

    <T> T callLongStep(Supplier<T> step);

    default void runLongStep(Runnable step) {
        callLongStep(() -> {
            step.run();
            return Boolean.TRUE;
        });
    }
}
