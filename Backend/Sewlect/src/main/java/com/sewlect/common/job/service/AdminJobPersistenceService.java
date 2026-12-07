package com.sewlect.common.job.service;

import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.common.job.domain.JobItemError;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.entity.AdminJob;
import com.sewlect.common.job.enums.AdminJobStatus;
import com.sewlect.common.job.repository.AdminJobRepository;
import com.sewlect.common.job.support.AdminJobJsonCodec;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Service
@AllArgsConstructor
public class AdminJobPersistenceService {

    private final AdminJobRepository adminJobRepository;
    private final AdminJobJsonCodec codec;
    private final Clock clock;

    @Transactional
    public AdminJob createQueued(JobHandler handler, JobParameters parameters, long total, @Nullable UUID startedBy) {
        AdminJob job = AdminJob.builder()
                .type(handler.type())
                .conflictGroup(handler.conflictGroup())
                .status(AdminJobStatus.QUEUED)
                .parameters(codec.encodeParameters(parameters))
                .total(total)
                .attempt(1)
                .startedBy(startedBy)
                .recentErrors(codec.encodeErrors(List.of()))
                .summary(codec.encodeSummary(Map.of()))
                .build();
        return adminJobRepository.saveAndFlush(job);
    }

    @Transactional(readOnly = true)
    public AdminJob get(UUID jobId) {
        return adminJobRepository.findById(jobId)
                .orElseThrow(() -> new ResourceNotFoundException("Job not found: " + jobId));
    }

    @Transactional
    public boolean markRunning(UUID jobId) {
        return adminJobRepository.markRunning(jobId, AdminJobStatus.QUEUED, AdminJobStatus.RUNNING, now()) == 1;
    }

    @Transactional
    public boolean saveProgress(UUID jobId, long processed, long failed, @Nullable String checkpoint,
                                List<JobItemError> recentErrors, Map<String, Long> summary) {
        return adminJobRepository.saveProgress(jobId, processed, failed, checkpoint, codec.encodeErrors(recentErrors),
                codec.encodeSummary(summary), AdminJobStatus.IN_PROGRESS, now()) == 1;
    }

    @Transactional
    public boolean touch(UUID jobId) {
        return adminJobRepository.touch(jobId, AdminJobStatus.IN_PROGRESS, now()) == 1;
    }

    @Transactional(readOnly = true)
    public boolean isCancelRequested(UUID jobId) {
        return adminJobRepository.findCancelRequestedById(jobId).orElse(true);
    }

    @Transactional
    public boolean finish(UUID jobId, Set<AdminJobStatus> expected, AdminJobStatus target,
                          @Nullable String errorMessage) {
        return adminJobRepository.finish(jobId, expected, target, errorMessage, now()) == 1;
    }

    @Transactional
    public boolean requestCancel(UUID jobId) {
        return adminJobRepository.requestCancel(jobId, AdminJobStatus.RUNNING, AdminJobStatus.CANCELLING, now()) == 1;
    }

    @Transactional
    public boolean requeue(UUID jobId) {
        return adminJobRepository.requeue(jobId, AdminJobStatus.RESUMABLE, AdminJobStatus.QUEUED, now()) == 1;
    }

    @Transactional
    public int interruptAll() {
        LocalDateTime now = now();
        int cancelled = adminJobRepository.transitionAll(
                Set.of(AdminJobStatus.CANCELLING), AdminJobStatus.CANCELLED, now, now);
        int interrupted = adminJobRepository.transitionAll(
                Set.of(AdminJobStatus.QUEUED, AdminJobStatus.RUNNING), AdminJobStatus.INTERRUPTED, null, now);
        return cancelled + interrupted;
    }

    @Transactional
    public int interruptStale(LocalDateTime cutoff) {
        LocalDateTime now = now();
        int cancelled = adminJobRepository.transitionStale(
                AdminJobStatus.CANCELLING, AdminJobStatus.CANCELLED, cutoff, now, now);
        int interrupted = adminJobRepository.transitionStale(
                AdminJobStatus.RUNNING, AdminJobStatus.INTERRUPTED, cutoff, null, now);
        return cancelled + interrupted;
    }

    private LocalDateTime now() {
        return LocalDateTime.now(clock);
    }
}
