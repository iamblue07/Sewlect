package com.sewlect.common.job.service;

import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.entity.AdminJob;
import com.sewlect.common.job.enums.AdminJobStatus;
import com.sewlect.common.job.properties.AdminJobProperties;
import com.sewlect.common.job.support.AdminJobJsonCodec;
import com.sewlect.common.job.support.JobHandlerRegistry;
import com.sewlect.common.job.support.TestJobHandler;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.scheduling.TaskScheduler;
import tools.jackson.databind.json.JsonMapper;

import java.time.Clock;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Consumer;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.ArgumentMatchers.startsWith;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AdminJobRunnerTest {

    private static final String TYPE = "TEST_JOB";

    @Mock
    private AdminJobPersistenceService persistenceService;

    @Mock
    private TaskScheduler taskScheduler;

    private final AdminJobJsonCodec codec = new AdminJobJsonCodec(JsonMapper.builder().build());
    private final UUID jobId = UUID.randomUUID();

    @Test
    void run_handlerCompletes_finishesSucceeded() {
        AdminJobRunner runner = runnerFor(context -> context.reportProgress(5, 0));
        stubClaimedJob();
        when(persistenceService.saveProgress(any(), anyLong(), anyLong(), any(), any(), any())).thenReturn(true);
        when(persistenceService.isCancelRequested(jobId)).thenReturn(false);

        runner.run(jobId);

        verify(persistenceService).finish(jobId, AdminJobStatus.IN_PROGRESS, AdminJobStatus.SUCCEEDED, null);
    }

    @Test
    void run_cancelRequested_finishesCancelled() {
        AdminJobRunner runner = runnerFor(context -> {
        });
        stubClaimedJob();
        when(persistenceService.saveProgress(any(), anyLong(), anyLong(), any(), any(), any())).thenReturn(true);
        when(persistenceService.isCancelRequested(jobId)).thenReturn(true);

        runner.run(jobId);

        verify(persistenceService).finish(jobId, AdminJobStatus.IN_PROGRESS, AdminJobStatus.CANCELLED, null);
    }

    @Test
    void run_handlerThrows_finishesFailedWithTheMessage() {
        AdminJobRunner runner = runnerFor(context -> {
            throw new IllegalStateException("classifier down");
        });
        stubClaimedJob();
        when(persistenceService.saveProgress(any(), anyLong(), anyLong(), any(), any(), any())).thenReturn(true);

        runner.run(jobId);

        verify(persistenceService).finish(eq(jobId), eq(AdminJobStatus.IN_PROGRESS), eq(AdminJobStatus.FAILED),
                startsWith("classifier down"));
    }

    @Test
    void run_jobNoLongerQueued_doesNotRunTheHandler() {
        boolean[] ran = {false};
        AdminJobRunner runner = runnerFor(context -> ran[0] = true);
        when(persistenceService.markRunning(jobId)).thenReturn(false);

        runner.run(jobId);

        verify(persistenceService, never()).finish(any(), any(), any(), isNull());
        assertThat(ran[0]).isFalse();
    }

    @Test
    void run_claimLostDuringTheRun_leavesTheStatusToTheSweeper() {
        AdminJobRunner runner = runnerFor(context -> context.reportProgress(1, 0));
        stubClaimedJob();
        when(persistenceService.saveProgress(any(), anyLong(), anyLong(), any(), any(), any())).thenReturn(false);

        runner.run(jobId);

        verify(persistenceService, never()).finish(any(), any(), any(), any());
    }

    private void stubClaimedJob() {
        when(persistenceService.markRunning(jobId)).thenReturn(true);
        when(persistenceService.get(jobId)).thenReturn(AdminJob.builder()
                .id(jobId)
                .type(TYPE)
                .conflictGroup(TYPE)
                .status(AdminJobStatus.RUNNING)
                .parameters(codec.encodeParameters(JobParameters.NONE))
                .total(10)
                .attempt(1)
                .recentErrors(codec.encodeErrors(List.of()))
                .summary(codec.encodeSummary(Map.of()))
                .build());
    }

    private AdminJobRunner runnerFor(Consumer<JobContext> body) {
        AdminJobProperties properties = new AdminJobProperties(Duration.ofMinutes(5), Duration.ofSeconds(30), 2, 2, 4, 20, 100, 50);
        return new AdminJobRunner(persistenceService, new JobHandlerRegistry(List.of(new TestJobHandler(TYPE, TYPE, body))),
                codec, taskScheduler, properties, Clock.systemUTC());
    }
}
