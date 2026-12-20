package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.domain.EmbeddingChunkResult;
import com.sewlect.catalog.domain.ProductDescription;
import com.sewlect.catalog.enums.EmbeddingTarget;
import com.sewlect.catalog.repository.ProductEmbeddingColumnRepository;
import com.sewlect.catalog.service.CatalogEmbeddingService;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.exception.ProviderAccountException;
import com.sewlect.common.job.domain.JobAvailability;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobUnavailableReason;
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
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class EmbedMissingJobHandlerTest {

    private static final String MODEL = "Qwen/Qwen3-Embedding-4B";

    @Mock
    private CatalogEmbeddingService catalogEmbeddingService;

    @Mock
    private ProductEmbeddingColumnRepository embeddingColumnRepository;

    @Mock
    private AiModelSelection aiModelSelection;

    private EmbedMissingJobHandler handler;

    @BeforeEach
    void setUp() {
        handler = new EmbedMissingJobHandler(catalogEmbeddingService, embeddingColumnRepository, aiModelSelection, ChunkedJobRunners.create());
    }

    @Test
    void total_isTheMissingCountCappedByTheLimit() {
        when(embeddingColumnRepository.countMissing(EmbeddingTarget.LIVE)).thenReturn(300L);

        assertThat(handler.total(JobParameters.NONE)).isEqualTo(300);
        assertThat(handler.total(new JobParameters(50, null, null, null, null, null, null, null))).isEqualTo(50);
    }

    @Test
    void run_selectsOnlyMissingLiveVectorsWithTheActiveModelAndMovesTheCursor() {
        ProductDescription first = new ProductDescription(UUID.randomUUID(), "a red dress");
        ProductDescription second = new ProductDescription(UUID.randomUUID(), "white sneakers");
        UUID failedId = UUID.randomUUID();
        when(aiModelSelection.embeddingModel()).thenReturn(MODEL);
        when(catalogEmbeddingService.chunkSize()).thenReturn(2);
        when(embeddingColumnRepository.findMissingAfter(EmbeddingTarget.LIVE, ProductEmbeddingColumnRepository.FIRST_ID, 2))
                .thenReturn(List.of(first, second));
        when(embeddingColumnRepository.findMissingAfter(EmbeddingTarget.LIVE, second.id(), 1)).thenReturn(List.of());
        when(catalogEmbeddingService.embedDescriptions(List.of(first, second), MODEL, EmbeddingTarget.LIVE))
                .thenReturn(new EmbeddingChunkResult(1, Map.of(failedId, "too long")));
        RecordingJobContext context = new RecordingJobContext(JobParameters.NONE, 2);

        handler.run(context);

        assertThat(context.processed()).isEqualTo(1);
        assertThat(context.failed()).isEqualTo(1);
        assertThat(context.errorSubjects()).containsExactly(failedId.toString());
        verify(embeddingColumnRepository).findMissingAfter(eq(EmbeddingTarget.LIVE), eq(second.id()), eq(1));
    }

    @Test
    void run_providerRefusal_failsTheJobAtOnceWithoutCountingTheChunk() {
        ProductDescription first = new ProductDescription(UUID.randomUUID(), "a red dress");
        when(aiModelSelection.embeddingModel()).thenReturn(MODEL);
        when(catalogEmbeddingService.chunkSize()).thenReturn(2);
        when(embeddingColumnRepository.findMissingAfter(EmbeddingTarget.LIVE, ProductEmbeddingColumnRepository.FIRST_ID, 2))
                .thenReturn(List.of(first));
        when(catalogEmbeddingService.embedDescriptions(List.of(first), MODEL, EmbeddingTarget.LIVE))
                .thenThrow(new ProviderAccountException("DeepInfra", 402, "Insufficient balance"));
        RecordingJobContext context = new RecordingJobContext(JobParameters.NONE, 2);

        assertThatThrownBy(() -> handler.run(context))
                .isInstanceOf(ProviderAccountException.class)
                .hasMessageStartingWith("DeepInfra refused the call (402): Insufficient balance");

        assertThat(context.processed()).isZero();
        assertThat(context.failed()).isZero();
    }

    @Test
    void availability_followsTheEmbeddingProvider() {
        when(catalogEmbeddingService.providerConfigured()).thenReturn(false, true);

        assertThat(handler.availability())
                .isEqualTo(JobAvailability.unavailable(JobUnavailableReason.PROVIDER_NOT_CONFIGURED));
        assertThat(handler.availability()).isEqualTo(JobAvailability.AVAILABLE);
    }
}
