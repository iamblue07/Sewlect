package com.sewlect.support;

import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.service.JobContext;
import org.jspecify.annotations.Nullable;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.function.Supplier;

public class RecordingJobContext implements JobContext {

    private final UUID jobId = UUID.randomUUID();
    private UUID startedBy = UUID.randomUUID();
    private final JobParameters parameters;
    private final long total;
    private final List<String> errorSubjects = new ArrayList<>();
    private final Map<String, Long> summary = new LinkedHashMap<>();
    private final List<long[]> progressReports = new ArrayList<>();
    private long processed;
    private long failed;
    private int longSteps;
    private int cancelAfterReports = -1;
    private @Nullable String checkpoint;

    public RecordingJobContext(JobParameters parameters, long total) {
        this.parameters = parameters;
        this.total = total;
    }

    public RecordingJobContext cancelAfterReports(int reports) {
        this.cancelAfterReports = reports;
        return this;
    }

    public RecordingJobContext withProcessed(long alreadyProcessed) {
        this.processed = alreadyProcessed;
        return this;
    }

    public RecordingJobContext withStartedBy(UUID admin) {
        this.startedBy = admin;
        return this;
    }

    public RecordingJobContext withCheckpoint(String savedCheckpoint) {
        this.checkpoint = savedCheckpoint;
        return this;
    }

    @Override
    public UUID jobId() {
        return jobId;
    }

    @Override
    public @Nullable UUID startedBy() {
        return startedBy;
    }

    @Override
    public JobParameters parameters() {
        return parameters;
    }

    @Override
    public int attempt() {
        return 1;
    }

    @Override
    public long total() {
        return total;
    }

    @Override
    public long processed() {
        return processed;
    }

    @Override
    public Optional<String> checkpoint() {
        return Optional.ofNullable(checkpoint);
    }

    @Override
    public void saveCheckpoint(String value) {
        this.checkpoint = value;
    }

    @Override
    public void recordItemError(@Nullable String subjectId, String message) {
        errorSubjects.add(subjectId);
    }

    @Override
    public void incrementSummary(String key, long delta) {
        summary.merge(key, delta, Long::sum);
    }

    @Override
    public void reportProgress(long processedDelta, long failedDelta) {
        processed += processedDelta;
        failed += failedDelta;
        progressReports.add(new long[]{processedDelta, failedDelta});
    }

    @Override
    public boolean cancelRequested() {
        return cancelAfterReports >= 0 && progressReports.size() >= cancelAfterReports;
    }

    @Override
    public <T> T callLongStep(Supplier<T> step) {
        longSteps++;
        return step.get();
    }

    public long failed() {
        return failed;
    }

    public List<String> errorSubjects() {
        return errorSubjects;
    }

    public Map<String, Long> summary() {
        return summary;
    }

    public int progressReports() {
        return progressReports.size();
    }

    public int longSteps() {
        return longSteps;
    }
}
