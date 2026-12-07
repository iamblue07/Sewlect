package com.sewlect.catalog.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.properties.CatalogEmbeddingProperties;
import com.sewlect.common.ai.config.DeepInfraConfig;
import com.sewlect.common.ai.util.EmbeddingVectorTruncator;
import com.sewlect.common.logging.enums.ExternalCallOutcome;
import com.sewlect.common.logging.support.ExternalCallLogger;
import lombok.AllArgsConstructor;
import org.springframework.ai.embedding.Embedding;
import org.springframework.ai.embedding.EmbeddingRequest;
import org.springframework.ai.embedding.EmbeddingResponse;
import org.springframework.ai.openai.OpenAiEmbeddingModel;
import org.springframework.ai.openai.OpenAiEmbeddingOptions;
import org.springframework.boot.autoconfigure.condition.ConditionalOnExpression;
import org.springframework.stereotype.Service;

import java.util.Comparator;
import java.util.List;

@Service
@AllArgsConstructor
@ConditionalOnExpression("'${spring.ai.model.embedding:ollama}' != 'ollama'")
public class DeepInfraEmbeddingService implements EmbeddingService {

    private static final String OPERATION = "embed-batch";

    private final OpenAiEmbeddingModel deepInfraEmbeddingModel;
    private final CatalogEmbeddingProperties properties;
    private final ExternalCallLogger externalCallLogger;

    @Override
    public List<float[]> embed(List<String> texts, String model) {
        long startedAt = System.nanoTime();
        EmbeddingResponse response;
        try {
            response = deepInfraEmbeddingModel.call(
                    new EmbeddingRequest(texts, OpenAiEmbeddingOptions.builder().model(model).build()));
        } catch (RuntimeException e) {
            logCall(startedAt, ExternalCallOutcome.PERMANENT_FAILURE);
            throw e;
        }
        List<Embedding> results = response.getResults();
        if (results.size() != texts.size()) {
            logCall(startedAt, ExternalCallOutcome.PERMANENT_FAILURE);
            throw new IllegalStateException("DeepInfra returned " + results.size() + " embeddings for "
                    + texts.size() + " texts");
        }
        logCall(startedAt, ExternalCallOutcome.SUCCESS);
        return results.stream()
                .sorted(Comparator.comparingInt(Embedding::getIndex))
                .map(embedding -> EmbeddingVectorTruncator.truncateAndNormalize(
                        embedding.getOutput(), Product.TEXT_EMBEDDING_DIMENSIONS))
                .toList();
    }

    @Override
    public int chunkSize() {
        return properties.remoteChunkSize();
    }

    private void logCall(long startedAt, ExternalCallOutcome outcome) {
        externalCallLogger.logCall(DeepInfraConfig.PROVIDER, OPERATION,
                ExternalCallLogger.elapsedMillisSince(startedAt), outcome);
    }
}
