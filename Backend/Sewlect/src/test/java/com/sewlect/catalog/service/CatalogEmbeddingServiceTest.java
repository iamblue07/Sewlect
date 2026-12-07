package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.EmbeddingChunkResult;
import com.sewlect.catalog.domain.ProductDescription;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.EmbeddingTarget;
import com.sewlect.catalog.properties.CatalogEmbeddingProperties;
import com.sewlect.catalog.repository.ProductEmbeddingColumnRepository;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.exception.ProviderAccountException;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class CatalogEmbeddingServiceTest {

    private static final String MODEL = "Qwen/Qwen3-Embedding-4B";

    @Mock
    private EmbeddingService embeddingService;

    @Mock
    private ProductRepository productRepository;

    @Mock
    private ProductEmbeddingColumnRepository embeddingColumnRepository;

    @Mock
    private AiModelSelection aiModelSelection;

    @Test
    void nextChunk_returnsUnembeddedProducts() {
        CatalogEmbeddingService service = serviceWithProperties(false, 0);
        Product product = productWithDescription("a red dress");
        when(productRepository.findAllByDescriptionIsNotNullAndTextEmbeddingIsNull(any()))
                .thenReturn(List.of(product));

        List<Product> chunk = service.nextChunk(Set.of());

        assertThat(chunk).containsExactly(product);
    }

    @Test
    void nextChunk_excludesGivenIds() {
        CatalogEmbeddingService service = serviceWithProperties(false, 0);
        UUID excludedId = UUID.randomUUID();
        when(productRepository.findAllByDescriptionIsNotNullAndTextEmbeddingIsNullAndIdNotIn(eq(Set.of(excludedId)), any()))
                .thenReturn(List.of());

        List<Product> chunk = service.nextChunk(Set.of(excludedId));

        assertThat(chunk).isEmpty();
    }

    @Test
    void nextChunk_limitReached_returnsEmptyWithoutQuerying() {
        CatalogEmbeddingService service = serviceWithProperties(true, 10);
        when(productRepository.countByTextEmbeddingIsNotNull()).thenReturn(10L);

        List<Product> chunk = service.nextChunk(Set.of());

        assertThat(chunk).isEmpty();
        verify(productRepository, never()).findAllByDescriptionIsNotNullAndTextEmbeddingIsNull(any());
    }

    @Test
    void embedChunk_assignsReturnedVectorToMatchingProduct() {
        CatalogEmbeddingService service = serviceWithProperties(false, 0);
        Product product = productWithDescription("a cotton t-shirt");
        float[] vector = new float[]{0.1f, 0.2f, 0.3f};
        when(aiModelSelection.embeddingModel()).thenReturn(MODEL);
        when(embeddingService.embed(List.of("a cotton t-shirt"), MODEL)).thenReturn(List.of(vector));

        service.embedChunk(List.of(product));

        assertThat(product.getTextEmbedding()).isEqualTo(vector);
        verify(productRepository).saveAll(List.of(product));
    }

    @Test
    void embedDescriptions_batchSucceeds_writesEveryVectorToTheTarget() {
        CatalogEmbeddingService service = serviceWithProperties(false, 0);
        ProductDescription first = new ProductDescription(UUID.randomUUID(), "a red dress");
        ProductDescription second = new ProductDescription(UUID.randomUUID(), "white sneakers");
        float[] firstVector = {0.1f};
        float[] secondVector = {0.2f};
        when(embeddingService.embed(List.of("a red dress", "white sneakers"), MODEL))
                .thenReturn(List.of(firstVector, secondVector));

        EmbeddingChunkResult result = service.embedDescriptions(List.of(first, second), MODEL, EmbeddingTarget.SHADOW);

        assertThat(result.succeeded()).isEqualTo(2);
        assertThat(result.failures()).isEmpty();
        verify(embeddingColumnRepository).write(EmbeddingTarget.SHADOW,
                Map.of(first.id(), firstVector, second.id(), secondVector));
    }

    @Test
    void embedDescriptions_batchFails_retriesItemByItemAndReportsTheFailedOne() {
        CatalogEmbeddingService service = serviceWithProperties(false, 0);
        ProductDescription good = new ProductDescription(UUID.randomUUID(), "a red dress");
        ProductDescription bad = new ProductDescription(UUID.randomUUID(), "broken");
        float[] goodVector = {0.1f};
        when(embeddingService.embed(List.of("a red dress", "broken"), MODEL))
                .thenThrow(new IllegalStateException("batch rejected"));
        when(embeddingService.embed(List.of("a red dress"), MODEL)).thenReturn(List.<float[]>of(goodVector));
        when(embeddingService.embed(List.of("broken"), MODEL)).thenThrow(new IllegalStateException("too long"));

        EmbeddingChunkResult result = service.embedDescriptions(List.of(good, bad), MODEL, EmbeddingTarget.LIVE);

        assertThat(result.succeeded()).isEqualTo(1);
        assertThat(result.failures()).containsOnlyKeys(bad.id());
        assertThat(result.failures().get(bad.id())).isEqualTo("too long");
        verify(embeddingColumnRepository).write(EmbeddingTarget.LIVE, Map.of(good.id(), goodVector));
    }

    @Test
    void embedDescriptions_providerRefusesTheBatch_rethrowsWithoutTheItemByItemFallback() {
        CatalogEmbeddingService service = serviceWithProperties(false, 0);
        ProductDescription first = new ProductDescription(UUID.randomUUID(), "a red dress");
        ProductDescription second = new ProductDescription(UUID.randomUUID(), "white sneakers");
        ProviderAccountException refusal = new ProviderAccountException("DeepInfra", 402, "Insufficient balance");
        when(embeddingService.embed(List.of("a red dress", "white sneakers"), MODEL)).thenThrow(refusal);

        assertThatThrownBy(() -> service.embedDescriptions(List.of(first, second), MODEL, EmbeddingTarget.LIVE))
                .isSameAs(refusal);

        verify(embeddingService, times(1)).embed(any(), any());
        verify(embeddingColumnRepository, never()).write(any(), any());
    }

    @Test
    void embedDescriptions_providerRefusesDuringTheFallback_stopsAtOnce() {
        CatalogEmbeddingService service = serviceWithProperties(false, 0);
        ProductDescription first = new ProductDescription(UUID.randomUUID(), "a red dress");
        ProductDescription second = new ProductDescription(UUID.randomUUID(), "white sneakers");
        when(embeddingService.embed(List.of("a red dress", "white sneakers"), MODEL))
                .thenThrow(new IllegalStateException("batch rejected"));
        when(embeddingService.embed(List.of("a red dress"), MODEL))
                .thenThrow(new ProviderAccountException("DeepInfra", 401, "Invalid API key"));

        assertThatThrownBy(() -> service.embedDescriptions(List.of(first, second), MODEL, EmbeddingTarget.LIVE))
                .isInstanceOf(ProviderAccountException.class);

        verify(embeddingService, never()).embed(List.of("white sneakers"), MODEL);
    }

    @Test
    void providerConfigured_followsTheEmbeddingService() {
        CatalogEmbeddingService service = serviceWithProperties(false, 0);
        when(embeddingService.configured()).thenReturn(false);

        assertThat(service.providerConfigured()).isFalse();
    }

    @Test
    void chunkSize_comesFromTheActiveEmbeddingService() {
        CatalogEmbeddingService service = serviceWithProperties(false, 0);
        when(embeddingService.chunkSize()).thenReturn(100);

        assertThat(service.chunkSize()).isEqualTo(100);
    }

    private CatalogEmbeddingService serviceWithProperties(boolean limitEnabled, int maxItems) {
        return new CatalogEmbeddingService(
                new CatalogEmbeddingProperties(true, maxItems, limitEnabled, 500, 100),
                embeddingService,
                productRepository,
                embeddingColumnRepository,
                aiModelSelection);
    }

    private Product productWithDescription(String description) {
        return Product.builder().id(UUID.randomUUID()).description(description).build();
    }
}
