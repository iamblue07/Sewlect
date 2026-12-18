package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.domain.EmbeddingChunkResult;
import com.sewlect.catalog.domain.ProductDescription;
import com.sewlect.catalog.enums.EmbeddingTarget;
import com.sewlect.catalog.repository.ProductEmbeddingColumnRepository;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.service.CatalogEmbeddingService;
import com.sewlect.common.ai.domain.EmbeddingShadow;
import com.sewlect.common.ai.enums.AiModelRole;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.exception.ProviderAccountException;
import com.sewlect.common.job.domain.JobAvailability;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobUnavailableReason;
import com.sewlect.common.persistence.support.ConnectionPoolRefresher;
import com.sewlect.support.RecordingJobContext;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ReembedAllJobHandlerTest {

    private static final String ACTIVE = "Qwen/Qwen3-Embedding-4B";
    private static final String NEXT = "Qwen/Qwen3-Embedding-8B";

    @Mock
    private CatalogEmbeddingService catalogEmbeddingService;

    @Mock
    private ProductEmbeddingColumnRepository embeddingColumnRepository;

    @Mock
    private ProductRepository productRepository;

    @Mock
    private AiModelSelection aiModelSelection;

    @Mock
    private ConnectionPoolRefresher connectionPoolRefresher;

    private ReembedAllJobHandler handler;
    private final ProductDescription product = new ProductDescription(UUID.randomUUID(), "a red dress");

    @BeforeEach
    void setUp() {
        handler = new ReembedAllJobHandler(catalogEmbeddingService, embeddingColumnRepository, productRepository,
                aiModelSelection, connectionPoolRefresher);
        lenient().when(aiModelSelection.embeddingModel()).thenReturn(ACTIVE);
        lenient().when(catalogEmbeddingService.chunkSize()).thenReturn(100);
    }

    @Test
    void run_activeModel_rewritesTheLiveColumnInPlaceWithACheckpoint() {
        when(embeddingColumnRepository.findDescribedAfter(ProductEmbeddingColumnRepository.FIRST_ID, 100))
                .thenReturn(List.of(product));
        when(embeddingColumnRepository.findDescribedAfter(product.id(), 100)).thenReturn(List.of());
        when(catalogEmbeddingService.embedDescriptions(List.of(product), ACTIVE, EmbeddingTarget.LIVE))
                .thenReturn(new EmbeddingChunkResult(1, Map.of()));
        RecordingJobContext context = new RecordingJobContext(JobParameters.NONE, 1);

        handler.run(context);

        assertThat(context.processed()).isEqualTo(1);
        assertThat(context.checkpoint()).contains(product.id().toString());
        verify(embeddingColumnRepository, never()).resetShadow();
        verify(embeddingColumnRepository, never()).buildShadowIndex();
    }

    @Test
    void run_anotherModel_resetsAndFillsTheShadowThenBuildsItsIndex() {
        when(aiModelSelection.embeddingShadow()).thenReturn(Optional.empty());
        when(embeddingColumnRepository.findMissingAfter(EmbeddingTarget.SHADOW, ProductEmbeddingColumnRepository.FIRST_ID, 100))
                .thenReturn(List.of(product));
        when(embeddingColumnRepository.findMissingAfter(EmbeddingTarget.SHADOW, product.id(), 100)).thenReturn(List.of());
        when(catalogEmbeddingService.embedDescriptions(List.of(product), NEXT, EmbeddingTarget.SHADOW))
                .thenReturn(new EmbeddingChunkResult(1, Map.of()));
        RecordingJobContext context = new RecordingJobContext(new JobParameters(null, NEXT, null, null, null, null, null, null), 1);

        handler.run(context);

        verify(embeddingColumnRepository).resetShadow();
        verify(connectionPoolRefresher).refresh();
        verify(aiModelSelection).setEmbeddingShadow(NEXT, context.startedBy());
        verify(embeddingColumnRepository).buildShadowIndex();
        assertThat(context.longSteps()).isEqualTo(2);
        assertThat(context.processed()).isEqualTo(1);
    }

    @Test
    void run_resumedShadowFill_keepsTheVectorsAlreadyWritten() {
        when(aiModelSelection.embeddingShadow()).thenReturn(Optional.of(new EmbeddingShadow(NEXT, false)));
        when(embeddingColumnRepository.findMissingAfter(eq(EmbeddingTarget.SHADOW), any(), eq(100))).thenReturn(List.of());
        RecordingJobContext context = new RecordingJobContext(new JobParameters(null, NEXT, null, null, null, null, null, null), 10);

        handler.run(context);

        verify(embeddingColumnRepository, never()).resetShadow();
        verify(embeddingColumnRepository).buildShadowIndex();
    }

    @Test
    void run_cancelledWhileFilling_doesNotBuildTheIndex() {
        when(aiModelSelection.embeddingShadow()).thenReturn(Optional.of(new EmbeddingShadow(NEXT, false)));
        when(embeddingColumnRepository.findMissingAfter(EmbeddingTarget.SHADOW, ProductEmbeddingColumnRepository.FIRST_ID, 100))
                .thenReturn(List.of(product));
        when(catalogEmbeddingService.embedDescriptions(List.of(product), NEXT, EmbeddingTarget.SHADOW))
                .thenReturn(new EmbeddingChunkResult(1, Map.of()));
        RecordingJobContext context = new RecordingJobContext(new JobParameters(null, NEXT, null, null, null, null, null, null), 10)
                .cancelAfterReports(1);

        handler.run(context);

        verify(embeddingColumnRepository, never()).buildShadowIndex();
    }

    @Test
    void validate_modelOutsideTheAllowList_isAFieldError() {
        when(aiModelSelection.isAllowed(AiModelRole.EMBEDDING, "other/model")).thenReturn(false);
        Map<String, String> errors = new LinkedHashMap<>();

        handler.validate(new JobParameters(null, "other/model", null, null, null, null, null, null), errors);

        assertThat(errors).containsOnlyKeys("model");
    }

    @Test
    void run_providerRefusal_failsTheJobAtOnceAndDoesNotBuildTheIndex() {
        when(aiModelSelection.embeddingShadow()).thenReturn(Optional.of(new EmbeddingShadow(NEXT, false)));
        when(embeddingColumnRepository.findMissingAfter(EmbeddingTarget.SHADOW, ProductEmbeddingColumnRepository.FIRST_ID, 100))
                .thenReturn(List.of(product));
        when(catalogEmbeddingService.embedDescriptions(List.of(product), NEXT, EmbeddingTarget.SHADOW))
                .thenThrow(new ProviderAccountException("DeepInfra", 403, "Forbidden"));
        RecordingJobContext context = new RecordingJobContext(new JobParameters(null, NEXT, null, null, null, null, null, null), 10);

        assertThatThrownBy(() -> handler.run(context))
                .isInstanceOf(ProviderAccountException.class)
                .hasMessageStartingWith("DeepInfra refused the call (403): Forbidden");

        assertThat(context.processed()).isZero();
        assertThat(context.failed()).isZero();
        verify(embeddingColumnRepository, never()).buildShadowIndex();
    }

    @Test
    void availability_followsTheEmbeddingProvider() {
        when(catalogEmbeddingService.providerConfigured()).thenReturn(false);

        assertThat(handler.availability())
                .isEqualTo(JobAvailability.unavailable(JobUnavailableReason.PROVIDER_NOT_CONFIGURED));
    }
}
