package com.sewlect.catalog.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.properties.CatalogEmbeddingProperties;
import com.sewlect.common.ai.util.EmbeddingVectorTruncator;
import com.sewlect.common.logging.support.ExternalCallLogger;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.ai.embedding.Embedding;
import org.springframework.ai.embedding.EmbeddingRequest;
import org.springframework.ai.embedding.EmbeddingResponse;
import org.springframework.ai.openai.OpenAiEmbeddingModel;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.assertj.core.api.Assertions.within;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class DeepInfraEmbeddingServiceTest {

    private static final int FULL_DIMENSIONS = 2560;

    @Mock
    private OpenAiEmbeddingModel embeddingModel;

    @Mock
    private ExternalCallLogger externalCallLogger;

    private DeepInfraEmbeddingService service;

    @BeforeEach
    void setUp() {
        service = new DeepInfraEmbeddingService(embeddingModel,
                new CatalogEmbeddingProperties(false, 0, false, 500, 100), externalCallLogger);
    }

    @Test
    void embed_truncatesAndNormalisesLikeTheOllamaImplementation() {
        float[] raw = fullVector();
        when(embeddingModel.call(any(EmbeddingRequest.class)))
                .thenReturn(new EmbeddingResponse(List.of(new Embedding(raw, 0))));

        float[] vector = service.embed(List.of("a red dress"), "Qwen/Qwen3-Embedding-4B").getFirst();

        assertThat(vector).hasSize(Product.TEXT_EMBEDDING_DIMENSIONS);
        assertThat(vector).containsExactly(EmbeddingVectorTruncator.truncateAndNormalize(raw,
                Product.TEXT_EMBEDDING_DIMENSIONS));
        double norm = 0;
        for (float value : vector) {
            norm += value * value;
        }
        assertThat(Math.sqrt(norm)).isCloseTo(1.0, within(1e-4));
    }

    @Test
    void embed_sendsTheModelChosenPerCall() {
        when(embeddingModel.call(any(EmbeddingRequest.class)))
                .thenReturn(new EmbeddingResponse(List.of(new Embedding(fullVector(), 0))));

        service.embed(List.of("a red dress"), "Qwen/Qwen3-Embedding-8B");

        ArgumentCaptor<EmbeddingRequest> request = ArgumentCaptor.forClass(EmbeddingRequest.class);
        verify(embeddingModel).call(request.capture());
        assertThat(request.getValue().getOptions().getModel()).isEqualTo("Qwen/Qwen3-Embedding-8B");
        assertThat(request.getValue().getInstructions()).containsExactly("a red dress");
    }

    @Test
    void embed_fewerVectorsThanTexts_fails() {
        when(embeddingModel.call(any(EmbeddingRequest.class)))
                .thenReturn(new EmbeddingResponse(List.of(new Embedding(fullVector(), 0))));

        assertThatThrownBy(() -> service.embed(List.of("one", "two"), "Qwen/Qwen3-Embedding-4B"))
                .isInstanceOf(IllegalStateException.class);
    }

    @Test
    void chunkSize_isTheRemoteChunkSize() {
        assertThat(service.chunkSize()).isEqualTo(100);
    }

    private float[] fullVector() {
        float[] raw = new float[FULL_DIMENSIONS];
        for (int i = 0; i < raw.length; i++) {
            raw[i] = (i % 7) - 3;
        }
        return raw;
    }
}
