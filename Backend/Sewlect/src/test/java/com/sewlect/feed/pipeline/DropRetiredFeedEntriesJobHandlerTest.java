package com.sewlect.feed.pipeline;

import com.sewlect.catalog.service.ProductRetirementService;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.feed.service.FeedUpkeepService;
import com.sewlect.support.RecordingJobContext;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.UUID;
import java.util.stream.Stream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class DropRetiredFeedEntriesJobHandlerTest {

    @Mock
    private ProductRetirementService productRetirementService;

    @Mock
    private FeedUpkeepService feedUpkeepService;

    private DropRetiredFeedEntriesJobHandler handler;
    private final List<UUID> retired = List.of(UUID.randomUUID());
    private final List<UUID> outfits = Stream.generate(UUID::randomUUID).limit(3).sorted().toList();

    @BeforeEach
    void setUp() {
        handler = new DropRetiredFeedEntriesJobHandler(productRetirementService, feedUpkeepService);
        when(productRetirementService.findRetiredIds()).thenReturn(retired);
        when(feedUpkeepService.findOutfitIdsHoldingProducts(retired)).thenReturn(outfits);
    }

    @Test
    void run_dropsTheUnseenEntriesOfEveryOutfitHoldingARetiredProduct() {
        when(feedUpkeepService.dropUnseenEntries(outfits)).thenReturn(7L);
        RecordingJobContext context = new RecordingJobContext(JobParameters.NONE, handler.total(JobParameters.NONE));

        handler.run(context);

        assertThat(context.processed()).isEqualTo(3);
        assertThat(context.summary()).containsEntry(DropRetiredFeedEntriesJobHandler.DELETED_ENTRIES, 7L);
        assertThat(context.checkpoint()).contains(outfits.getLast().toString());
    }

    @Test
    void run_resumed_skipsTheOutfitsBeforeTheCheckpoint() {
        when(feedUpkeepService.dropUnseenEntries(outfits.subList(1, 3))).thenReturn(2L);
        RecordingJobContext context = new RecordingJobContext(JobParameters.NONE, 3)
                .withProcessed(1)
                .withCheckpoint(outfits.getFirst().toString());

        handler.run(context);

        verify(feedUpkeepService).dropUnseenEntries(outfits.subList(1, 3));
        assertThat(context.processed()).isEqualTo(3);
    }
}
