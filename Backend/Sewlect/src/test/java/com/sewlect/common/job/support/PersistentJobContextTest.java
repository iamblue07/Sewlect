package com.sewlect.common.job.support;

import com.sewlect.common.job.domain.JobItemError;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.entity.AdminJob;
import com.sewlect.common.job.enums.AdminJobStatus;
import com.sewlect.common.job.service.AdminJobPersistenceService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.scheduling.TaskScheduler;
import tools.jackson.databind.json.JsonMapper;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ScheduledFuture;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.doReturn;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class PersistentJobContextTest {

    private static final Clock CLOCK = Clock.fixed(Instant.parse("2026-12-06T10:00:00Z"), ZoneOffset.UTC);

    @Mock
    private AdminJobPersistenceService persistenceService;

    @Mock
    private TaskScheduler taskScheduler;

    private final AdminJobJsonCodec codec = new AdminJobJsonCodec(JsonMapper.builder().build());
    private AdminJob job;

    @BeforeEach
    void setUp() {
        job = AdminJob.builder()
                .id(UUID.randomUUID())
                .type("TEST_JOB")
                .conflictGroup("TEST_JOB")
                .status(AdminJobStatus.RUNNING)
                .parameters(codec.encodeParameters(JobParameters.NONE))
                .total(100)
                .processed(30)
                .attempt(2)
                .recentErrors(codec.encodeErrors(List.of()))
                .summary(codec.encodeSummary(Map.of("FIX", 3L)))
                .build();
    }

    @Test
    void reportProgress_continuesTheSavedCountAndPersistsSummaryAndCheckpoint() {
        PersistentJobContext context = context();
        when(persistenceService.saveProgress(any(), anyLong(), anyLong(), any(), any(), any())).thenReturn(true);

        context.incrementSummary("FIX", 2);
        context.saveCheckpoint("cursor-1");
        context.reportProgress(10, 1);

        assertThat(context.processed()).isEqualTo(40);
        assertThat(context.remaining()).isEqualTo(60);
        verify(persistenceService).saveProgress(eq(job.getId()), eq(40L), eq(1L), eq("cursor-1"), eq(List.of()),
                eq(Map.of("FIX", 5L)));
    }

    @Test
    void recordItemError_keepsOnlyTheTwentyMostRecent() {
        PersistentJobContext context = context();
        when(persistenceService.saveProgress(any(), anyLong(), anyLong(), isNull(), any(), any())).thenReturn(true);

        for (int i = 0; i < 25; i++) {
            context.recordItemError("item-" + i, "failed");
        }
        context.reportProgress(0, 25);

        @SuppressWarnings("unchecked")
        ArgumentCaptor<List<JobItemError>> errors = ArgumentCaptor.forClass(List.class);
        verify(persistenceService).saveProgress(eq(job.getId()), eq(30L), eq(25L), isNull(), errors.capture(), any());
        assertThat(errors.getValue()).hasSize(PersistentJobContext.RECENT_ERROR_LIMIT);
        assertThat(errors.getValue().getFirst().subjectId()).isEqualTo("item-5");
        assertThat(errors.getValue().getLast().subjectId()).isEqualTo("item-24");
    }

    @Test
    void cancelRequested_readsTheFlagSavedByTheCancelEndpoint() {
        PersistentJobContext context = context();
        when(persistenceService.isCancelRequested(job.getId())).thenReturn(true);

        assertThat(context.cancelRequested()).isTrue();
    }

    @Test
    void reportProgress_rowNoLongerInProgress_marksTheClaimLostAndStopsTheHandler() {
        PersistentJobContext context = context();
        when(persistenceService.saveProgress(any(), anyLong(), anyLong(), any(), any(), any())).thenReturn(false);

        context.reportProgress(5, 0);

        assertThat(context.isLost()).isTrue();
        assertThat(context.cancelRequested()).isTrue();
    }

    @Test
    void runLongStep_schedulesAHeartbeatAndCancelsItAfterTheStep() {
        PersistentJobContext context = context();
        ScheduledFuture<?> heartbeat = mock(ScheduledFuture.class);
        doReturn(heartbeat).when(taskScheduler).scheduleAtFixedRate(any(Runnable.class), any(Instant.class),
                eq(Duration.ofSeconds(30)));
        boolean[] ran = {false};

        context.runLongStep(() -> ran[0] = true);

        assertThat(ran[0]).isTrue();
        verify(heartbeat).cancel(false);
    }

    private PersistentJobContext context() {
        return new PersistentJobContext(job, JobParameters.NONE, codec, persistenceService, taskScheduler,
                Duration.ofSeconds(30), CLOCK);
    }
}
