package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.service.CatalogAuditReviewService;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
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
class AuditBulkRetireJobHandlerTest {

    @Mock
    private CatalogAuditReviewService reviewService;

    private AuditBulkRetireJobHandler handler;

    @BeforeEach
    void setUp() {
        handler = new AuditBulkRetireJobHandler(reviewService,
                ChunkedJobRunners.create());
    }

    @Test
    void sharesTheAuditConflictGroupAndAcceptsOnlyMaxScore() {
        assertThat(handler.type()).isEqualTo("AUDIT_BULK_RETIRE");
        assertThat(handler.conflictGroup()).isEqualTo(CatalogAuditJobHandler.CONFLICT_GROUP);
        assertThat(handler.acceptedParameters()).containsExactly(JobParameter.MAX_SCORE);
        assertThat(handler.availability().available()).isTrue();
    }

    @Test
    void validate_requiresAMaxScoreBetweenZeroAndOneInclusive() {
        Map<String, String> missing = new HashMap<>();
        handler.validate(JobParameters.NONE, missing);
        Map<String, String> negative = new HashMap<>();
        handler.validate(parameters(-0.1), negative);
        Map<String, String> tooHigh = new HashMap<>();
        handler.validate(parameters(1.01), tooHigh);
        Map<String, String> zero = new HashMap<>();
        handler.validate(parameters(0.0), zero);
        Map<String, String> one = new HashMap<>();
        handler.validate(parameters(1.0), one);

        assertThat(missing).containsEntry("maxScore", "is required");
        assertThat(negative).containsEntry("maxScore", "must be between 0 and 1");
        assertThat(tooHigh).containsEntry("maxScore", "must be between 0 and 1");
        assertThat(zero).isEmpty();
        assertThat(one).isEmpty();
    }

    @Test
    void total_isTheCandidateCount() {
        when(reviewService.findBulkRetireCandidates(0.2)).thenReturn(List.of(UUID.randomUUID(), UUID.randomUUID()));

        assertThat(handler.total(parameters(0.2))).isEqualTo(2);
    }

    @Test
    void run_retiresEachCandidateAndCountsRetiredSkippedAndFailed() {
        UUID retired = UUID.randomUUID();
        UUID skipped = UUID.randomUUID();
        UUID broken = UUID.randomUUID();
        when(reviewService.findBulkRetireCandidates(0.2)).thenReturn(List.of(retired, skipped, broken));
        RecordingJobContext context = new RecordingJobContext(parameters(0.2), 3);
        when(reviewService.retireIfStillCandidate(retired, 0.2, context.startedBy())).thenReturn(true);
        when(reviewService.retireIfStillCandidate(skipped, 0.2, context.startedBy())).thenReturn(false);
        when(reviewService.retireIfStillCandidate(broken, 0.2, context.startedBy()))
                .thenThrow(new IllegalStateException("gone"));

        handler.run(context);

        assertThat(context.summary()).containsEntry(AuditBulkRetireJobHandler.RETIRED, 1L)
                .containsEntry(AuditBulkRetireJobHandler.SKIPPED, 1L);
        assertThat(context.processed()).isEqualTo(2);
        assertThat(context.failed()).isEqualTo(1);
        assertThat(context.errorSubjects()).containsExactly(broken.toString());
    }

    @Test
    void run_stopsWhenCancelled() {
        List<UUID> candidates = IntStream.range(0, 120).mapToObj(i -> UUID.randomUUID()).toList();
        when(reviewService.findBulkRetireCandidates(0.3)).thenReturn(candidates);
        when(reviewService.retireIfStillCandidate(any(), anyDouble(), any())).thenReturn(true);
        RecordingJobContext context = new RecordingJobContext(parameters(0.3), 120).cancelAfterReports(1);

        handler.run(context);

        verify(reviewService, times(50)).retireIfStillCandidate(any(), eq(0.3), any());
        assertThat(context.summary()).containsEntry(AuditBulkRetireJobHandler.RETIRED, 50L);
    }

    @Test
    void run_resumeWorksThroughTheCandidatesStillOpen() {
        List<UUID> remaining = IntStream.range(0, 70).mapToObj(i -> UUID.randomUUID()).toList();
        when(reviewService.findBulkRetireCandidates(0.3)).thenReturn(remaining);
        when(reviewService.retireIfStillCandidate(any(), anyDouble(), any())).thenReturn(true);
        RecordingJobContext context = new RecordingJobContext(parameters(0.3), 120).withProcessed(50);

        handler.run(context);

        verify(reviewService, times(70)).retireIfStillCandidate(any(), eq(0.3), any());
        assertThat(context.summary()).containsEntry(AuditBulkRetireJobHandler.RETIRED, 70L);
    }

    @Test
    void run_withNoCandidatesRetiresNothing() {
        when(reviewService.findBulkRetireCandidates(0.1)).thenReturn(List.of());
        RecordingJobContext context = new RecordingJobContext(parameters(0.1), 0);

        handler.run(context);

        verify(reviewService, never()).retireIfStillCandidate(any(), anyDouble(), any());
        assertThat(context.processed()).isZero();
    }

    private static JobParameters parameters(double maxScore) {
        return new JobParameters(null, null, null, null, null, maxScore, null, null);
    }
}
