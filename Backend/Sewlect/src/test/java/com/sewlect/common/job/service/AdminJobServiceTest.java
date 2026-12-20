package com.sewlect.common.job.service;

import ch.qos.logback.classic.Level;
import com.sewlect.common.exception.ConflictException;
import com.sewlect.common.exception.FieldValidationException;
import com.sewlect.common.exception.ServiceUnavailableException;
import com.sewlect.common.job.domain.JobAvailability;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.dto.AdminJobResponse;
import com.sewlect.common.job.dto.JobTypeResponse;
import com.sewlect.common.job.dto.StartJobRequest;
import com.sewlect.common.job.entity.AdminJob;
import com.sewlect.common.job.enums.AdminJobStatus;
import com.sewlect.common.job.enums.JobUnavailableReason;
import com.sewlect.common.job.properties.AdminJobProperties;
import com.sewlect.common.job.repository.AdminJobRepository;
import com.sewlect.common.job.support.AdminJobJsonCodec;
import com.sewlect.common.job.support.AdminJobResponseAssembler;
import com.sewlect.common.job.support.JobHandlerRegistry;
import com.sewlect.common.job.support.TestJobHandler;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.support.LogCapture;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.task.AsyncTaskExecutor;
import org.springframework.core.task.TaskRejectedException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import tools.jackson.databind.json.JsonMapper;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AdminJobServiceTest {

    private static final String TYPE = "TEST_JOB";
    private static final String GROUP = "TEST_GROUP";
    private static final String AI_TYPE = "AI_JOB";
    private static final String AI_GROUP = "AI_GROUP";

    @Mock
    private AdminJobRepository adminJobRepository;

    @Mock
    private AdminJobPersistenceService persistenceService;

    @Mock
    private AdminJobRunner runner;

    @Mock
    private AsyncTaskExecutor executor;

    @Mock
    private SecurityEventLogger securityEventLogger;

    private final AdminJobJsonCodec codec = new AdminJobJsonCodec(JsonMapper.builder().build());
    private final UUID adminId = UUID.randomUUID();
    private AdminJobService service;

    @BeforeEach
    void setUp() {
        JobHandlerRegistry registry = new JobHandlerRegistry(List.of(
                new TestJobHandler(TYPE, GROUP, context -> {
                }),
                new TestJobHandler(AI_TYPE, AI_GROUP, context -> {
                }).withAvailability(JobAvailability.unavailable(JobUnavailableReason.PROVIDER_NOT_CONFIGURED))));
        service = new AdminJobService(adminJobRepository, persistenceService, runner, registry,
                new AdminJobResponseAssembler(codec), executor, securityEventLogger,
                new AdminJobProperties(Duration.ofMinutes(5), Duration.ofSeconds(30), 2, 2, 4, 20, 100, 50));
    }

    @Test
    void listTypes_describesEachHandler() {
        List<JobTypeResponse> types = service.listTypes();

        assertThat(types).containsExactly(
                new JobTypeResponse(AI_TYPE, "admin.job.test", AI_GROUP, List.of("limit"), false,
                        JobUnavailableReason.PROVIDER_NOT_CONFIGURED),
                new JobTypeResponse(TYPE, "admin.job.test", GROUP, List.of("limit"), true, null));
    }

    @Test
    void start_queuesTheJobWithItsTotalDispatchesItAndLogsTheEvent() {
        AdminJob job = job(AdminJobStatus.QUEUED);
        when(persistenceService.createQueued(any(), eq(new JobParameters(40, null, null, null, null, null, null, null)), eq(40L), eq(adminId)))
                .thenReturn(job);
        when(persistenceService.get(job.getId())).thenReturn(job);

        var response = service.start(new StartJobRequest(TYPE, 40, null, null, null, null, null, null, null), adminId);

        assertThat(response.id()).isEqualTo(job.getId());
        assertThat(response.status()).isEqualTo(AdminJobStatus.QUEUED);
        verify(executor).submit(any(Runnable.class));
        verify(securityEventLogger).adminJobStarted(adminId, job.getId(), TYPE);
    }

    @Test
    void start_unknownType_isAFieldError() {
        assertThatThrownBy(() -> service.start(new StartJobRequest("NOPE", null, null, null, null, null, null, null, null), adminId))
                .isInstanceOfSatisfying(FieldValidationException.class,
                        e -> assertThat(e.getFieldErrors()).containsKey("type"));
    }

    @Test
    void start_reauditOnAnotherJobType_isAFieldError() {
        assertThatThrownBy(() -> service.start(new StartJobRequest(TYPE, null, null, null, null, true, null, null, null), adminId))
                .isInstanceOfSatisfying(FieldValidationException.class,
                        e -> assertThat(e.getFieldErrors()).containsOnlyKeys("reaudit"));
        verify(persistenceService, never()).createQueued(any(), any(), anyLong(), any());
    }

    @Test
    void start_maxScoreOnAJobThatDoesNotAcceptIt_isAFieldError() {
        assertThatThrownBy(() -> service.start(new StartJobRequest(TYPE, null, null, null, null, null, 0.2, null, null), adminId))
                .isInstanceOfSatisfying(FieldValidationException.class,
                        e -> assertThat(e.getFieldErrors()).containsOnlyKeys("maxScore"));
        verify(persistenceService, never()).createQueued(any(), any(), anyLong(), any());
    }

    @Test
    void start_parameterTheHandlerDoesNotAccept_isAFieldError() {
        assertThatThrownBy(() -> service.start(new StartJobRequest(TYPE, null, "some-model", null, 0.5, null, null, null, null), adminId))
                .isInstanceOfSatisfying(FieldValidationException.class,
                        e -> assertThat(e.getFieldErrors()).containsOnlyKeys("model", "minConfidence"));
        verify(persistenceService, never()).createQueued(any(), any(), anyLong(), any());
    }

    @Test
    void start_handlerValidationFailure_isAFieldError() {
        assertThatThrownBy(() -> service.start(new StartJobRequest(TYPE, 5000, null, null, null, null, null, null, null), adminId))
                .isInstanceOfSatisfying(FieldValidationException.class,
                        e -> assertThat(e.getFieldErrors()).containsEntry("limit", "must be at most 1000"));
    }

    @Test
    void start_activeJobInTheSameGroup_is409NamingTheActiveJob() {
        AdminJob active = job(AdminJobStatus.RUNNING);
        when(adminJobRepository.existsByConflictGroupAndStatusIn(GROUP, AdminJobStatus.ACTIVE)).thenReturn(true);
        when(adminJobRepository.findFirstByConflictGroupAndStatusIn(GROUP, AdminJobStatus.ACTIVE))
                .thenReturn(Optional.of(active));

        assertThatThrownBy(() -> service.start(new StartJobRequest(TYPE, null, null, null, null, null, null, null, null), adminId))
                .isInstanceOf(ConflictException.class)
                .hasMessageContaining(active.getId().toString())
                .hasMessageContaining("running");
        verify(persistenceService, never()).createQueued(any(), any(), anyLong(), any());
    }

    @Test
    void start_raceLostOnThePartialUniqueIndex_is409() {
        when(persistenceService.createQueued(any(), any(), anyLong(), any()))
                .thenThrow(new DataIntegrityViolationException("uq_admin_jobs_active_conflict_group"));

        assertThatThrownBy(() -> service.start(new StartJobRequest(TYPE, null, null, null, null, null, null, null, null), adminId))
                .isInstanceOf(ConflictException.class);
    }

    @Test
    void start_executorFull_failsTheJobAndAnswers503() {
        AdminJob job = job(AdminJobStatus.QUEUED);
        when(persistenceService.createQueued(any(), any(), anyLong(), any())).thenReturn(job);
        when(executor.submit(any(Runnable.class))).thenThrow(new TaskRejectedException("full"));

        assertThatThrownBy(() -> service.start(new StartJobRequest(TYPE, null, null, null, null, null, null, null, null), adminId))
                .isInstanceOf(ServiceUnavailableException.class);
        verify(persistenceService).finish(eq(job.getId()), eq(AdminJobStatus.ACTIVE), eq(AdminJobStatus.FAILED), any());
        verify(securityEventLogger, never()).adminJobStarted(any(), any(), any());
    }

    @Test
    void cancel_runningJob_requestsCancellation() {
        AdminJob job = job(AdminJobStatus.RUNNING);
        when(persistenceService.get(job.getId())).thenReturn(job);
        when(persistenceService.requestCancel(job.getId())).thenReturn(true);

        service.cancel(job.getId(), adminId);

        verify(persistenceService).requestCancel(job.getId());
        verify(securityEventLogger).adminJobCancelled(adminId, job.getId());
    }

    @Test
    void cancel_queuedJob_isCancelledAtOnce() {
        AdminJob job = job(AdminJobStatus.QUEUED);
        when(persistenceService.get(job.getId())).thenReturn(job);
        when(persistenceService.finish(job.getId(), Set.of(AdminJobStatus.QUEUED), AdminJobStatus.CANCELLED, null))
                .thenReturn(true);

        service.cancel(job.getId(), adminId);

        verify(persistenceService).finish(job.getId(), Set.of(AdminJobStatus.QUEUED), AdminJobStatus.CANCELLED, null);
    }

    @Test
    void cancel_finishedJob_is409() {
        AdminJob job = job(AdminJobStatus.SUCCEEDED);
        when(persistenceService.get(job.getId())).thenReturn(job);

        assertThatThrownBy(() -> service.cancel(job.getId(), adminId)).isInstanceOf(ConflictException.class);
        verify(securityEventLogger, never()).adminJobCancelled(any(), any());
    }

    @Test
    void resume_interruptedJob_requeuesAndDispatches() {
        AdminJob job = job(AdminJobStatus.INTERRUPTED);
        when(persistenceService.get(job.getId())).thenReturn(job);
        when(persistenceService.requeue(job.getId())).thenReturn(true);

        service.resume(job.getId(), adminId);

        verify(persistenceService).requeue(job.getId());
        verify(executor).submit(any(Runnable.class));
        verify(securityEventLogger).adminJobResumed(adminId, job.getId());
    }

    @Test
    void resume_succeededJob_is409() {
        AdminJob job = job(AdminJobStatus.SUCCEEDED);
        when(persistenceService.get(job.getId())).thenReturn(job);

        assertThatThrownBy(() -> service.resume(job.getId(), adminId)).isInstanceOf(ConflictException.class);
        verify(persistenceService, never()).requeue(any());
    }

    @Test
    void resume_whileAnotherJobOfTheGroupRuns_is409() {
        AdminJob job = job(AdminJobStatus.FAILED);
        when(persistenceService.get(job.getId())).thenReturn(job);
        when(adminJobRepository.existsByConflictGroupAndStatusIn(GROUP, AdminJobStatus.ACTIVE)).thenReturn(true);
        when(adminJobRepository.findFirstByConflictGroupAndStatusIn(GROUP, AdminJobStatus.ACTIVE))
                .thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.resume(job.getId(), adminId)).isInstanceOf(ConflictException.class);
        verify(persistenceService, never()).requeue(any());
    }

    @Test
    void start_unavailableType_is503NamingTheReasonAndLogsOneWarning() {
        try (LogCapture logs = LogCapture.of(AdminJobService.class)) {
            assertThatThrownBy(() -> service.start(new StartJobRequest(AI_TYPE, null, null, null, null, null, null, null, null), adminId))
                    .isInstanceOf(ServiceUnavailableException.class)
                    .hasMessageContaining("PROVIDER_NOT_CONFIGURED")
                    .hasMessageContaining("DEEPINFRA_API_KEY");

            assertThat(logs.messages(Level.WARN)).singleElement()
                    .satisfies(message -> assertThat(message).contains(adminId.toString(), AI_TYPE));
        }
        verify(persistenceService, never()).createQueued(any(), any(), anyLong(), any());
        verify(executor, never()).submit(any(Runnable.class));
    }

    @Test
    void start_availableTypeNextToAnUnavailableOne_stillStarts() {
        AdminJob job = job(AdminJobStatus.QUEUED);
        when(persistenceService.createQueued(any(), any(), anyLong(), eq(adminId))).thenReturn(job);
        when(persistenceService.get(job.getId())).thenReturn(job);

        service.start(new StartJobRequest(TYPE, null, null, null, null, null, null, null, null), adminId);

        verify(executor).submit(any(Runnable.class));
    }

    @Test
    void resume_unavailableType_is503() {
        AdminJob job = job(AdminJobStatus.FAILED, AI_TYPE, AI_GROUP);
        when(persistenceService.get(job.getId())).thenReturn(job);

        assertThatThrownBy(() -> service.resume(job.getId(), adminId))
                .isInstanceOf(ServiceUnavailableException.class);
        verify(persistenceService, never()).requeue(any());
    }

    @Test
    void list_withoutType_listsEveryType() {
        Pageable pageable = PageRequest.of(0, 20);
        when(adminJobRepository.findAllByOrderByCreatedAtDescIdDesc(pageable))
                .thenReturn(new PageImpl<>(List.of(job(AdminJobStatus.SUCCEEDED)), pageable, 1));

        assertThat(service.list(null, null, 0, 20).items()).hasSize(1);
    }

    @Test
    void list_singleType_filtersByThatType() {
        Pageable pageable = PageRequest.of(0, 20);
        when(adminJobRepository.findByTypeInOrderByCreatedAtDescIdDesc(Set.of(TYPE), pageable))
                .thenReturn(new PageImpl<>(List.of(job(AdminJobStatus.SUCCEEDED)), pageable, 1));

        assertThat(service.list(null, List.of(TYPE), 0, 20).items()).extracting(AdminJobResponse::type)
                .containsExactly(TYPE);
    }

    @Test
    void list_repeatedTypesWithStatus_filtersByBoth() {
        Pageable pageable = PageRequest.of(0, 20);
        when(adminJobRepository.findByStatusAndTypeInOrderByCreatedAtDescIdDesc(AdminJobStatus.FAILED,
                Set.of(TYPE, AI_TYPE), pageable))
                .thenReturn(new PageImpl<>(List.of(), pageable, 0));

        assertThat(service.list(AdminJobStatus.FAILED, List.of(TYPE, AI_TYPE, TYPE), 0, 20).items()).isEmpty();
        verify(adminJobRepository).findByStatusAndTypeInOrderByCreatedAtDescIdDesc(AdminJobStatus.FAILED,
                Set.of(TYPE, AI_TYPE), pageable);
    }

    @Test
    void list_unknownType_isAFieldErrorOnType() {
        assertThatThrownBy(() -> service.list(null, List.of(TYPE, "NOPE"), 0, 20))
                .isInstanceOfSatisfying(FieldValidationException.class,
                        exception -> assertThat(exception.getFieldErrors()).containsKey("type"));
    }

    private AdminJob job(AdminJobStatus status) {
        return job(status, TYPE, GROUP);
    }

    private AdminJob job(AdminJobStatus status, String type, String group) {
        return AdminJob.builder()
                .id(UUID.randomUUID())
                .type(type)
                .conflictGroup(group)
                .status(status)
                .parameters(codec.encodeParameters(JobParameters.NONE))
                .total(100)
                .attempt(1)
                .recentErrors(codec.encodeErrors(List.of()))
                .summary(codec.encodeSummary(Map.of()))
                .createdAt(LocalDateTime.of(2026, 12, 6, 10, 0))
                .build();
    }
}
