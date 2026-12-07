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
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Limit;
import org.springframework.stereotype.Service;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor
public class CatalogEmbeddingService {

    public static final String EMBEDDINGS_JOB_GROUP = "EMBEDDINGS";

    private final CatalogEmbeddingProperties properties;
    private final EmbeddingService embeddingService;
    private final ProductRepository productRepository;
    private final ProductEmbeddingColumnRepository embeddingColumnRepository;
    private final AiModelSelection aiModelSelection;

    public List<Product> nextChunk(Set<UUID> excludeIds) {
        if (properties.limitEnabled() && productRepository.countByTextEmbeddingIsNotNull() >= properties.maxItems()) {
            return List.of();
        }
        return excludeIds.isEmpty()
                ? productRepository.findAllByDescriptionIsNotNullAndTextEmbeddingIsNull(Limit.of(properties.chunkSize()))
                : productRepository.findAllByDescriptionIsNotNullAndTextEmbeddingIsNullAndIdNotIn(excludeIds, Limit.of(properties.chunkSize()));
    }

    public void embedChunk(List<Product> products) {
        List<String> descriptions = products.stream().map(Product::getDescription).toList();
        List<float[]> embeddings = embeddingService.embed(descriptions, aiModelSelection.embeddingModel());

        for (int i = 0; i < products.size(); i++) {
            products.get(i).setTextEmbedding(embeddings.get(i));
        }

        productRepository.saveAll(products);
    }

    public int chunkSize() {
        return embeddingService.chunkSize();
    }

    public boolean providerConfigured() {
        return embeddingService.configured();
    }

    public EmbeddingChunkResult embedDescriptions(List<ProductDescription> chunk, String model, EmbeddingTarget target) {
        try {
            embeddingColumnRepository.write(target, embed(chunk, model));
            return new EmbeddingChunkResult(chunk.size(), Map.of());
        } catch (ProviderAccountException e) {
            throw e;
        } catch (RuntimeException e) {
            log.warn("Chunk of {} failed as a batch, retrying item by item: {}", chunk.size(), e.getMessage());
            return embedItemByItem(chunk, model, target);
        }
    }

    private EmbeddingChunkResult embedItemByItem(List<ProductDescription> chunk, String model, EmbeddingTarget target) {
        int succeeded = 0;
        Map<UUID, String> failures = new LinkedHashMap<>();
        for (ProductDescription product : chunk) {
            try {
                embeddingColumnRepository.write(target, embed(List.of(product), model));
                succeeded++;
            } catch (ProviderAccountException e) {
                throw e;
            } catch (RuntimeException e) {
                log.error("Failed to embed product {}: {}", product.id(), e.getMessage());
                failures.put(product.id(), String.valueOf(e.getMessage()));
            }
        }
        return new EmbeddingChunkResult(succeeded, failures);
    }

    private Map<UUID, float[]> embed(List<ProductDescription> products, String model) {
        List<float[]> vectors = embeddingService.embed(products.stream().map(ProductDescription::description).toList(), model);
        Map<UUID, float[]> byId = new LinkedHashMap<>();
        for (int i = 0; i < products.size(); i++) {
            byId.put(products.get(i).id(), vectors.get(i));
        }
        return byId;
    }
}
