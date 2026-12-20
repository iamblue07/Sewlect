package com.sewlect.outfit.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.ai.config.DeepInfraConfig;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.ai.support.EmbeddingVectorTruncator;
import com.sewlect.common.logging.enums.ExternalCallOutcome;
import com.sewlect.common.logging.support.ExternalCallLogger;
import lombok.AllArgsConstructor;
import org.springframework.ai.embedding.Embedding;
import org.springframework.ai.embedding.EmbeddingRequest;
import org.springframework.ai.openai.OpenAiEmbeddingModel;
import org.springframework.ai.openai.OpenAiEmbeddingOptions;
import org.springframework.data.domain.Vector;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@AllArgsConstructor
public class PromptQueryEmbeddingService {

    private static final String OPERATION_EMBED = "embed-query";

    private final OpenAiEmbeddingModel openAiEmbeddingModel;
    private final ExternalCallLogger externalCallLogger;
    private final AiModelSelection aiModelSelection;

    public Vector embed(String text) {
        return embedAll(List.of(text)).getFirst();
    }

    public List<Vector> embedAll(List<String> texts) {
        long startedAt = System.nanoTime();
        List<float[]> rawEmbeddings;
        try {
            EmbeddingRequest request = new EmbeddingRequest(texts,
                    OpenAiEmbeddingOptions.builder().model(aiModelSelection.embeddingModel()).build());
            rawEmbeddings = openAiEmbeddingModel.call(request).getResults().stream()
                    .map(Embedding::getOutput)
                    .toList();
        } catch (RuntimeException e) {
            externalCallLogger.logCall(DeepInfraConfig.PROVIDER, OPERATION_EMBED, ExternalCallLogger.elapsedMillisSince(startedAt),
                    ExternalCallOutcome.PERMANENT_FAILURE);
            throw e;
        }

        externalCallLogger.logCall(DeepInfraConfig.PROVIDER, OPERATION_EMBED, ExternalCallLogger.elapsedMillisSince(startedAt), ExternalCallOutcome.SUCCESS);
        return rawEmbeddings.stream()
                .map(raw -> Vector.of(EmbeddingVectorTruncator.truncateAndNormalize(raw, Product.TEXT_EMBEDDING_DIMENSIONS)))
                .toList();
    }
}
