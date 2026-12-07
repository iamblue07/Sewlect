package com.sewlect.common.job.service;

import com.sewlect.common.exception.ConflictException;
import com.sewlect.common.exception.FieldValidationException;
import com.sewlect.common.exception.ServiceUnavailableException;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.dto.AdminJobPageResponse;
import com.sewlect.common.job.dto.AdminJobResponse;
import com.sewlect.common.job.dto.JobTypeResponse;
import com.sewlect.common.job.dto.StartJobRequest;
import com.sewlect.common.job.entity.AdminJob;
import com.sewlect.common.job.enums.AdminJobStatus;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.repository.AdminJobRepository;
import com.sewlect.common.job.support.AdminJobResponseAssembler;
import com.sewlect.common.job.support.JobHandlerRegistry;
import com.sewlect.common.logging.support.SecurityEventLogger;
import lombok.extern.slf4j.Slf4j;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.core.task.AsyncTaskExecutor;
import org.springframework.core.task.TaskRejectedException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Slf4j
@Service
public class AdminJobService {

    private static final String QUEUE_FULL_MESSAGE = "The job queue is full - try again shortly";

    private final AdminJobRepository adminJobRepository;
    private final AdminJobPersistenceService persistenceService;
    private final AdminJobRunner runner;
    private final JobHandlerRegistry handlerRegistry;
    private final AdminJobResponseAssembler assembler;
    private final AsyncTaskExecutor adminJobExecutor;
    private final SecurityEventLogger securityEventLogger;

    public AdminJobService(AdminJobRepository adminJobRepository,
                           AdminJobPersistenceService persistenceService,
                           AdminJobRunner runner,
                           JobHandlerRegistry handlerRegistry,
                           AdminJobResponseAssembler assembler,
                           @Qualifier("adminJobExecutor") AsyncTaskExecutor adminJobExecutor,
                           SecurityEventLogger securityEventLogger) {
        this.adminJobRepository = adminJobRepository;
        this.persistenceService = persistenceService;
        this.runner = runner;
        this.handlerRegistry = handlerRegistry;
        this.assembler = assembler;
        this.adminJobExecutor = adminJobExecutor;
        this.securityEventLogger = securityEventLogger;
    }

    public List<JobTypeResponse> listTypes() {
        return handlerRegistry.all().stream()
                .map(handler -> new JobTypeResponse(handler.type(), handler.labelKey(), handler.conflictGroup(),
                        handler.acceptedParameters().stream().map(JobParameter::fieldName).sorted().toList()))
                .toList();
    }

    public AdminJobResponse start(StartJobRequest request, UUID adminId) {
        JobHandler handler = handlerRegistry.find(request.type()).orElseThrow(() ->
                new FieldValidationException(Map.of("type", "is not a known job type")));
        JobParameters parameters = new JobParameters(
                request.limit(), request.model(), request.thresholds(), request.minConfidence(),
                request.reaudit());
        validate(handler, parameters);
        requireNoActiveJob(handler.conflictGroup());

        AdminJob job;
        try {
            job = persistenceService.createQueued(handler, parameters, handler.total(parameters), adminId);
        } catch (DataIntegrityViolationException e) {
            throw activeJobConflict(handler.conflictGroup());
        }
        dispatch(job.getId());
        securityEventLogger.adminJobStarted(adminId, job.getId(), job.getType());
        return assembler.toResponse(persistenceService.get(job.getId()));
    }

    @Transactional(readOnly = true)
    public AdminJobPageResponse list(@Nullable AdminJobStatus status, Pageable pageable) {
        Page<AdminJob> page = status == null
                ? adminJobRepository.findAllByOrderByCreatedAtDescIdDesc(pageable)
                : adminJobRepository.findByStatusOrderByCreatedAtDescIdDesc(status, pageable);
        return new AdminJobPageResponse(page.getContent().stream().map(assembler::toResponse).toList(),
                page.getNumber(), page.getSize(), page.getTotalElements(), page.getTotalPages());
    }

    public AdminJobResponse get(UUID jobId) {
        return assembler.toResponse(persistenceService.get(jobId));
    }

    @Transactional(readOnly = true)
    public List<AdminJobResponse> findActive() {
        return adminJobRepository.findByStatusInOrderByCreatedAtAsc(AdminJobStatus.ACTIVE).stream()
                .map(assembler::toResponse)
                .toList();
    }

    public boolean hasActive(String conflictGroup) {
        return adminJobRepository.existsByConflictGroupAndStatusIn(conflictGroup, AdminJobStatus.ACTIVE);
    }

    public Optional<AdminJobResponse> findActive(String conflictGroup) {
        return adminJobRepository.findFirstByConflictGroupAndStatusIn(conflictGroup, AdminJobStatus.ACTIVE)
                .map(assembler::toResponse);
    }

    public AdminJobResponse cancel(UUID jobId, UUID adminId) {
        AdminJob job = persistenceService.get(jobId);
        boolean changed = switch (job.getStatus()) {
            case RUNNING -> persistenceService.requestCancel(jobId);
            case QUEUED, INTERRUPTED -> persistenceService.finish(
                    jobId, Set.of(job.getStatus()), AdminJobStatus.CANCELLED, null);
            case CANCELLING -> true;
            default -> false;
        };
        if (!changed) {
            throw new ConflictException("Job " + jobId + " is " + persistenceService.get(jobId).getStatus()
                    + " and can no longer be cancelled");
        }
        securityEventLogger.adminJobCancelled(adminId, jobId);
        return get(jobId);
    }

    public AdminJobResponse resume(UUID jobId, UUID adminId) {
        AdminJob job = persistenceService.get(jobId);
        if (!AdminJobStatus.RESUMABLE.contains(job.getStatus())) {
            throw new ConflictException("Job " + jobId + " is " + job.getStatus()
                    + "; only an interrupted or failed job can be resumed");
        }
        requireNoActiveJob(job.getConflictGroup());
        boolean requeued;
        try {
            requeued = persistenceService.requeue(jobId);
        } catch (DataIntegrityViolationException e) {
            throw activeJobConflict(job.getConflictGroup());
        }
        if (!requeued) {
            throw new ConflictException("Job " + jobId + " changed status while resuming - reload it");
        }
        dispatch(jobId);
        securityEventLogger.adminJobResumed(adminId, jobId);
        return get(jobId);
    }

    private void validate(JobHandler handler, JobParameters parameters) {
        Map<String, String> fieldErrors = new LinkedHashMap<>();
        for (JobParameter parameter : parameters.present()) {
            if (!handler.acceptedParameters().contains(parameter)) {
                fieldErrors.put(parameter.fieldName(), "is not accepted by " + handler.type());
            }
        }
        if (fieldErrors.isEmpty()) {
            handler.validate(parameters, fieldErrors);
        }
        if (!fieldErrors.isEmpty()) {
            throw new FieldValidationException(fieldErrors);
        }
    }

    private void requireNoActiveJob(String conflictGroup) {
        if (hasActive(conflictGroup)) {
            throw activeJobConflict(conflictGroup);
        }
    }

    private ConflictException activeJobConflict(String conflictGroup) {
        return adminJobRepository.findFirstByConflictGroupAndStatusIn(conflictGroup, AdminJobStatus.ACTIVE)
                .map(active -> new ConflictException("A " + active.getType() + " job (" + active.getId()
                        + ") is already " + active.getStatus().name().toLowerCase() + " in group " + conflictGroup))
                .orElseGet(() -> new ConflictException("Another job in group " + conflictGroup + " is active"));
    }

    private void dispatch(UUID jobId) {
        try {
            adminJobExecutor.submit(() -> runner.run(jobId));
        } catch (TaskRejectedException e) {
            log.warn("Admin job {} was rejected by a full executor", jobId);
            persistenceService.finish(jobId, AdminJobStatus.ACTIVE, AdminJobStatus.FAILED, QUEUE_FULL_MESSAGE);
            throw new ServiceUnavailableException(QUEUE_FULL_MESSAGE);
        }
    }
}
