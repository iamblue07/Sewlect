package com.sewlect.feed.pipeline;

import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.feed.properties.FeedUpkeepProperties;
import com.sewlect.feed.service.FeedUpkeepService;
import com.sewlect.outfit.enums.OutfitDefect;
import com.sewlect.outfit.service.OutfitDefectService;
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
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class DropRetiredFeedEntriesJobHandlerTest {

    private static final int DELETE_CHUNK = 500;

    @Mock
    private FeedUpkeepService feedUpkeepService;

    @Mock
    private OutfitDefectService outfitDefectService;

    private DropRetiredFeedEntriesJobHandler handler;
    private final UUID retired = UUID.randomUUID();
    private final UUID unprofiled = UUID.randomUUID();
    private final UUID ruleBreaking = UUID.randomUUID();
    private final UUID healthy = UUID.randomUUID();

    @BeforeEach
    void setUp() {
        handler = new DropRetiredFeedEntriesJobHandler(feedUpkeepService, outfitDefectService,
                new FeedUpkeepProperties(DELETE_CHUNK), ChunkedJobRunners.create());
    }

    @Test
    void describesItself_keepingTheStoredTypeName() {
        assertThat(handler.type()).isEqualTo("DROP_RETIRED_FEED_ENTRIES");
        assertThat(handler.acceptedParameters()).isEmpty();
    }

    @Test
    void total_isTheNumberOfQueuedOutfits() {
        when(feedUpkeepService.countQueuedOutfits()).thenReturn(1_234L);

        assertThat(handler.total(JobParameters.NONE)).isEqualTo(1_234);
    }

    @Test
    void run_dropsTheUnseenEntriesOfEveryDefectiveOutfitAndCountsThemByDefect() {
        List<UUID> chunk = List.of(retired, unprofiled, ruleBreaking, healthy);
        when(feedUpkeepService.findQueuedOutfitIdsAfter(null, DELETE_CHUNK)).thenReturn(chunk);
        when(feedUpkeepService.findQueuedOutfitIdsAfter(healthy, DELETE_CHUNK)).thenReturn(List.of());
        when(outfitDefectService.findDefects(chunk)).thenReturn(Map.of(
                OutfitDefect.RETIRED, List.of(retired),
                OutfitDefect.UNPROFILED, List.of(unprofiled),
                OutfitDefect.RULE_BREAKING, List.of(ruleBreaking)));
        when(feedUpkeepService.dropUnseenEntries(List.of(retired))).thenReturn(3L);
        when(feedUpkeepService.dropUnseenEntries(List.of(unprofiled))).thenReturn(2L);
        when(feedUpkeepService.dropUnseenEntries(List.of(ruleBreaking))).thenReturn(1L);
        RecordingJobContext context = new RecordingJobContext(JobParameters.NONE, 4);

        handler.run(context);

        assertThat(context.summary()).containsOnly(
                Map.entry(DropRetiredFeedEntriesJobHandler.DROPPED, 6L),
                Map.entry("droppedRetired", 3L),
                Map.entry("droppedUnprofiled", 2L),
                Map.entry("droppedRuleBreaking", 1L));
        assertThat(context.processed()).isEqualTo(4);
        assertThat(context.checkpoint()).contains(healthy.toString());
        verify(feedUpkeepService, never()).dropUnseenEntries(List.of(healthy));
    }

    @Test
    void run_resumed_continuesAfterTheCheckpoint() {
        when(feedUpkeepService.findQueuedOutfitIdsAfter(retired, DELETE_CHUNK)).thenReturn(List.of());
        RecordingJobContext context = new RecordingJobContext(JobParameters.NONE, 3)
                .withProcessed(1)
                .withCheckpoint(retired.toString());

        handler.run(context);

        verify(feedUpkeepService).findQueuedOutfitIdsAfter(retired, DELETE_CHUNK);
        verify(outfitDefectService, never()).findDefects(any());
    }

    @Test
    void run_cancelBetweenChunks_stopsBeforeTheNextChunk() {
        when(feedUpkeepService.findQueuedOutfitIdsAfter(null, DELETE_CHUNK))
                .thenReturn(List.of(healthy));
        when(outfitDefectService.findDefects(List.of(healthy))).thenReturn(Map.of());
        RecordingJobContext context = new RecordingJobContext(JobParameters.NONE, 50).cancelAfterReports(1);

        handler.run(context);

        verify(feedUpkeepService, never()).findQueuedOutfitIdsAfter(eq(healthy), anyInt());
    }
}
