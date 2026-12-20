package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.service.CatalogAuditReviewService;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.support.ChunkedJobRunners;
import com.sewlect.support.RecordingJobContext;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyDouble;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AuditBulkApplyJobHandlerTest {

    @Mock
    private CatalogAuditReviewService reviewService;

    private AuditBulkApplyJobHandler handler;

    @BeforeEach
    void setUp() {
        handler = new AuditBulkApplyJobHandler(reviewService,
                ChunkedJobRunners.create());
    }

    @Test
    void sharesTheAuditConflictGroup() {
        assertThat(handler.conflictGroup()).isEqualTo(CatalogAuditJobHandler.CONFLICT_GROUP);
    }

    @Test
    void validate_requiresAConfidenceBetweenZeroAndOne() {
        Map<String, String> missing = new HashMap<>();
        handler.validate(JobParameters.NONE, missing);
        Map<String, String> tooHigh = new HashMap<>();
        handler.validate(parameters(1.5), tooHigh);
        Map<String, String> valid = new HashMap<>();
        handler.validate(parameters(0.9), valid);

        assertThat(missing).containsKey("minConfidence");
        assertThat(tooHigh).containsKey("minConfidence");
        assertThat(valid).isEmpty();
    }

    @Test
    void total_isTheCandidateCount() {
        when(reviewService.findBulkCandidates(0.9)).thenReturn(List.of(UUID.randomUUID(), UUID.randomUUID()));

        assertThat(handler.total(parameters(0.9))).isEqualTo(2);
    }

    @Test
    void run_appliesEachCandidateAndCountsAppliedSkippedAndFailed() {
        UUID applied = UUID.randomUUID();
        UUID skipped = UUID.randomUUID();
        UUID broken = UUID.randomUUID();
        when(reviewService.findBulkCandidates(0.9)).thenReturn(List.of(applied, skipped, broken));
        RecordingJobContext context = new RecordingJobContext(parameters(0.9), 3);
        when(reviewService.applySuggested(applied, 0.9, context.startedBy())).thenReturn(true);
        when(reviewService.applySuggested(skipped, 0.9, context.startedBy())).thenReturn(false);
        when(reviewService.applySuggested(broken, 0.9, context.startedBy()))
                .thenThrow(new IllegalStateException("gone"));

        handler.run(context);

        assertThat(context.summary()).containsEntry(AuditBulkApplyJobHandler.APPLIED, 1L)
                .containsEntry(AuditBulkApplyJobHandler.SKIPPED, 1L);
        assertThat(context.processed()).isEqualTo(2);
        assertThat(context.failed()).isEqualTo(1);
        assertThat(context.errorSubjects()).containsExactly(broken.toString());
    }

    @Test
    void run_stopsWhenCancelled() {
        List<UUID> candidates = IntStream.range(0, 120).mapToObj(i -> UUID.randomUUID()).toList();
        when(reviewService.findBulkCandidates(0.8)).thenReturn(candidates);
        when(reviewService.applySuggested(any(), anyDouble(), any())).thenReturn(true);
        RecordingJobContext context = new RecordingJobContext(parameters(0.8), 120).cancelAfterReports(1);

        handler.run(context);

        verify(reviewService, times(50)).applySuggested(any(), eq(0.8), any());
        assertThat(context.summary()).containsEntry(AuditBulkApplyJobHandler.APPLIED, 50L);
    }

    @Test
    void run_withNoCandidatesAppliesNothing() {
        when(reviewService.findBulkCandidates(0.95)).thenReturn(List.of());
        RecordingJobContext context = new RecordingJobContext(parameters(0.95), 0);

        handler.run(context);

        verify(reviewService, never()).applySuggested(any(), anyDouble(), any());
        assertThat(context.processed()).isZero();
    }

    private static JobParameters parameters(double minConfidence) {
        return new JobParameters(null, null, null, minConfidence, null, null, null, null);
    }
}
