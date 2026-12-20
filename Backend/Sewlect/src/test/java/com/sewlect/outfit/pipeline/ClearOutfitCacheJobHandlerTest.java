package com.sewlect.outfit.pipeline;

import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.outfit.support.OutfitViewCache;
import com.sewlect.support.ChunkedJobRunners;
import com.sewlect.support.RecordingJobContext;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ClearOutfitCacheJobHandlerTest {

    @Mock
    private OutfitViewCache outfitViewCache;

    private ClearOutfitCacheJobHandler handler;

    @BeforeEach
    void setUp() {
        handler = new ClearOutfitCacheJobHandler(outfitViewCache, ChunkedJobRunners.create());
    }

    @Test
    void acceptsNoParametersAndHasOneStep() {
        assertThat(handler.acceptedParameters()).isEmpty();
        assertThat(handler.total(JobParameters.NONE)).isEqualTo(1);
    }

    @Test
    void run_clearsTheCacheAsALongStepAndRecordsTheDeletedKeys() {
        when(outfitViewCache.clearAll()).thenReturn(1234L);
        RecordingJobContext context = new RecordingJobContext(JobParameters.NONE, 1);

        handler.run(context);

        assertThat(context.summary()).containsEntry(ClearOutfitCacheJobHandler.DELETED_KEYS, 1234L);
        assertThat(context.longSteps()).isEqualTo(1);
        assertThat(context.processed()).isEqualTo(1);
    }

    @Test
    void run_alreadyDone_doesNothing() {
        RecordingJobContext context = new RecordingJobContext(JobParameters.NONE, 1).withProcessed(1);

        handler.run(context);

        verifyNoInteractions(outfitViewCache);
        assertThat(context.progressReports()).isZero();
    }
}
