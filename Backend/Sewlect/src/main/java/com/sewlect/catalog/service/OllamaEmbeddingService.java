package com.sewlect.catalog.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.properties.CatalogEmbeddingProperties;
import com.sewlect.common.ai.support.EmbeddingVectorTruncator;
import lombok.AllArgsConstructor;
import org.springframework.ai.ollama.OllamaEmbeddingModel;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@AllArgsConstructor
@ConditionalOnProperty(name = "spring.ai.model.embedding", havingValue = "ollama", matchIfMissing = true)
public class OllamaEmbeddingService implements EmbeddingService {

    private final OllamaEmbeddingModel ollamaEmbeddingModel;
    private final CatalogEmbeddingProperties properties;

    @Override
    public List<float[]> embed(List<String> texts, String model) {
        return ollamaEmbeddingModel.embed(texts).stream()
                .map(embedding -> EmbeddingVectorTruncator.truncateAndNormalize(embedding, Product.TEXT_EMBEDDING_DIMENSIONS))
                .toList();
    }

    @Override
    public int chunkSize() {
        return properties.chunkSize();
    }
}
