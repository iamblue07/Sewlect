package com.sewlect.common.job.service;

import com.sewlect.common.exception.ConflictException;
import com.sewlect.common.exception.FieldValidationException;
import com.sewlect.common.exception.ServiceUnavailableException;
import com.sewlect.common.job.domain.JobAvailability;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.dto.AdminJobPageResponse;
import com.sewlect.common.job.dto.AdminJobResponse;
import com.sewlect.common.job.dto.JobTypeResponse;
import com.sewlect.common.job.dto.StartJobRequest;
import com.sewlect.common.job.entity.AdminJob;
import com.sewlect.common.job.enums.AdminJobStatus;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.enums.JobUnavailableReason;
import com.sewlect.common.job.properties.AdminJobProperties;
import com.sewlect.common.job.repository.AdminJobRepository;
import com.sewlect.common.job.support.AdminJobResponseAssembler;
import com.sewlect.common.job.support.JobHandlerRegistry;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.common.persistence.support.PageRequests;
import com.sewlect.common.persistence.support.PageSizes;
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
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Slf4j
@Service
public class AdminJobService {

    private final AdminJobRepository adminJobRepository;
    private final AdminJobPersistenceService persistenceService;
    private final AdminJobRunner runner;
    private final JobHandlerRegistry handlerRegistry;
    private final AdminJobResponseAssembler assembler;
    private final AsyncTaskExecutor adminJobExecutor;
    private final SecurityEventLogger securityEventLogger;
    private final AdminJobProperties properties;

    public AdminJobService(AdminJobRepository adminJobRepository,
                           AdminJobPersistenceService persistenceService,
                           AdminJobRunner runner,
                           JobHandlerRegistry handlerRegistry,
                           AdminJobResponseAssembler assembler,
                           @Qualifier("adminJobExecutor") AsyncTaskExecutor adminJobExecutor,
                           SecurityEventLogger securityEventLogger,
                           AdminJobProperties properties) {
        this.adminJobRepository = adminJobRepository;
        this.persistenceService = persistenceService;
        this.runner = runner;
        this.handlerRegistry = handlerRegistry;
        this.assembler = assembler;
        this.adminJobExecutor = adminJobExecutor;
        this.securityEventLogger = securityEventLogger;
        this.properties = properties;
    }

    public List<JobTypeResponse> listTypes() {
        return handlerRegistry.all().stream()
                .map(assembler::toTypeResponse)
                .toList();
    }

    public AdminJobResponse start(StartJobRequest request, UUID adminId) {
        JobHandler handler = handlerRegistry.find(request.type()).orElseThrow(() ->
                new FieldValidationException(Map.of("type", "is not a known job type")));
        requireAvailable(handler, adminId);
        JobParameters parameters = new JobParameters(
                request.limit(), request.model(), request.thresholds(), request.minConfidence(),
                request.reaudit(), request.maxScore(), request.dryRun(), request.mode());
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
    public AdminJobPageResponse list(@Nullable AdminJobStatus status, @Nullable List<String> types, int pageNumber,
                                     @Nullable Integer size) {
        Pageable pageable = PageRequests.of(pageNumber, PageSizes.clampToRange(size, properties.pageLimits()));
        Set<String> typeFilter = requireKnownTypes(types);
        Page<AdminJob> page;
        if (typeFilter.isEmpty()) {
            page = status == null
                    ? adminJobRepository.findAllByOrderByCreatedAtDescIdDesc(pageable)
                    : adminJobRepository.findByStatusOrderByCreatedAtDescIdDesc(status, pageable);
        } else {
            page = status == null
                    ? adminJobRepository.findByTypeInOrderByCreatedAtDescIdDesc(typeFilter, pageable)
                    : adminJobRepository.findByStatusAndTypeInOrderByCreatedAtDescIdDesc(status, typeFilter, pageable);
        }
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
        requireAvailable(handlerRegistry.get(job.getType()), adminId);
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

    private void requireAvailable(JobHandler handler, UUID adminId) {
        JobAvailability availability = handler.availability();
        JobUnavailableReason reason = availability.reason();
        if (reason == null) {
            return;
        }
        log.warn("Admin {} tried to run an unavailable {} job: {}", adminId, handler.type(), reason);
        throw new ServiceUnavailableException(handler.type() + " can't run: " + reason.description()
                + " (" + reason + ")");
    }

    private Set<String> requireKnownTypes(@Nullable List<String> types) {
        if (types == null || types.isEmpty()) {
            return Set.of();
        }
        Set<String> requested = new LinkedHashSet<>(types);
        List<String> unknown = requested.stream().filter(type -> handlerRegistry.find(type).isEmpty()).toList();
        if (!unknown.isEmpty()) {
            throw new FieldValidationException(Map.of("type", "contains unknown job types: " + String.join(", ", unknown)));
        }
        return requested;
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
                        + ") is already " + active.getStatus().name().toLowerCase(Locale.ROOT) + " in group " + conflictGroup))
                .orElseGet(() -> new ConflictException("Another job in group " + conflictGroup + " is active"));
    }

    private void dispatch(UUID jobId) {
        try {
            adminJobExecutor.submit(() -> runner.run(jobId));
        } catch (TaskRejectedException e) {
            log.warn("Admin job {} was rejected by a full executor", jobId);
            ServiceUnavailableException queueFull = ServiceUnavailableException.queueFull("job");
            persistenceService.finish(jobId, AdminJobStatus.ACTIVE, AdminJobStatus.FAILED, queueFull.getMessage());
            throw queueFull;
        }
    }
}
