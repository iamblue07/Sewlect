package com.sewlect.outfit.pipeline;

import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.outfit.domain.RescoreOutcome;
import com.sewlect.outfit.properties.OutfitRescoreProperties;
import com.sewlect.outfit.service.OutfitRescoreService;
import com.sewlect.outfit.support.OutfitViewCache;
import com.sewlect.support.ChunkedJobRunners;
import com.sewlect.support.RecordingJobContext;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class OutfitRescoreJobHandlerTest {

    private static final int CHUNK = 200;

    @Mock
    private OutfitRescoreService outfitRescoreService;

    @Mock
    private OutfitViewCache outfitViewCache;

    private OutfitRescoreJobHandler handler;

    @BeforeEach
    void setUp() {
        handler = new OutfitRescoreJobHandler(outfitRescoreService, outfitViewCache, new OutfitRescoreProperties(CHUNK), ChunkedJobRunners.create());
    }

    @Test
    void describesItself() {
        assertThat(handler.type()).isEqualTo("OUTFIT_RESCORE");
        assertThat(handler.labelKey()).isEqualTo("admin.job.outfitRescore");
        assertThat(handler.acceptedParameters()).isEmpty();
    }

    @Test
    void total_isThePendingCount() {
        when(outfitRescoreService.countPending()).thenReturn(321L);

        assertThat(handler.total(JobParameters.NONE)).isEqualTo(321);
    }

    @Test
    void run_rescoresChunkByChunkEvictingTheCachedViewsAndCheckpointingTheLastId() {
        UUID first = UUID.randomUUID();
        UUID second = UUID.randomUUID();
        UUID third = UUID.randomUUID();
        when(outfitRescoreService.findPendingAfter(null, CHUNK))
                .thenReturn(List.of(first, second));
        when(outfitRescoreService.findPendingAfter(second, CHUNK)).thenReturn(List.of(third));
        when(outfitRescoreService.findPendingAfter(third, CHUNK)).thenReturn(List.of());
        when(outfitRescoreService.rescore(List.of(first, second))).thenReturn(new RescoreOutcome(List.of(first), 1));
        when(outfitRescoreService.rescore(List.of(third))).thenReturn(new RescoreOutcome(List.of(third), 0));
        RecordingJobContext context = new RecordingJobContext(JobParameters.NONE, 3);

        handler.run(context);

        verify(outfitViewCache).evict(List.of(first));
        verify(outfitViewCache).evict(List.of(third));
        assertThat(context.summary()).containsOnly(Map.entry(OutfitRescoreJobHandler.RESCORED, 2L),
                Map.entry(OutfitRescoreJobHandler.SKIPPED, 1L));
        assertThat(context.processed()).isEqualTo(3);
        assertThat(context.checkpoint()).contains(third.toString());
    }

    @Test
    void run_resumed_continuesAfterTheCheckpoint() {
        UUID checkpoint = UUID.randomUUID();
        when(outfitRescoreService.findPendingAfter(checkpoint, CHUNK)).thenReturn(List.of());

        handler.run(new RecordingJobContext(JobParameters.NONE, 5).withCheckpoint(checkpoint.toString()));

        verify(outfitRescoreService, never()).rescore(any());
    }

    @Test
    void run_cancelled_stopsBeforeTheNextChunk() {
        UUID first = UUID.randomUUID();
        when(outfitRescoreService.findPendingAfter(null, CHUNK)).thenReturn(List.of(first));
        when(outfitRescoreService.rescore(List.of(first))).thenReturn(new RescoreOutcome(List.of(first), 0));

        handler.run(new RecordingJobContext(JobParameters.NONE, 400).cancelAfterReports(1));

        verify(outfitRescoreService, never()).findPendingAfter(first, CHUNK);
    }
}
