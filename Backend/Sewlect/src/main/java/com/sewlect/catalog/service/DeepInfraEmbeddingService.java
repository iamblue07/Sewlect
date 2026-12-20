package com.sewlect.catalog.service;

import com.openai.errors.OpenAIServiceException;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.properties.CatalogEmbeddingProperties;
import com.sewlect.common.ai.config.DeepInfraConfig;
import com.sewlect.common.ai.properties.DeepInfraProperties;
import com.sewlect.common.ai.support.EmbeddingVectorTruncator;
import com.sewlect.common.ai.support.ProviderErrorReasons;
import com.sewlect.common.exception.ProviderAccountException;
import com.sewlect.common.logging.enums.ExternalCallOutcome;
import com.sewlect.common.logging.support.ExternalCallLogger;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.ai.embedding.Embedding;
import org.springframework.ai.embedding.EmbeddingRequest;
import org.springframework.ai.embedding.EmbeddingResponse;
import org.springframework.ai.openai.OpenAiEmbeddingModel;
import org.springframework.ai.openai.OpenAiEmbeddingOptions;
import org.springframework.boot.autoconfigure.condition.ConditionalOnExpression;
import org.springframework.stereotype.Service;
import tools.jackson.databind.json.JsonMapper;

import java.util.Comparator;
import java.util.List;
import java.util.regex.Pattern;

@Service
@AllArgsConstructor
@ConditionalOnExpression("'${spring.ai.model.embedding:ollama}' != 'ollama'")
public class DeepInfraEmbeddingService implements EmbeddingService {

    private static final String OPERATION = "embed-batch";
    private static final Pattern STATUS_PREFIX = Pattern.compile("^\\d{3}:\\s*");
    private static final String UNKNOWN_REASON = "Unknown";

    private final OpenAiEmbeddingModel deepInfraEmbeddingModel;
    private final CatalogEmbeddingProperties properties;
    private final DeepInfraProperties deepInfraProperties;
    private final ExternalCallLogger externalCallLogger;
    private final JsonMapper jsonMapper;

    @Override
    public List<float[]> embed(List<String> texts, String model) {
        long startedAt = System.nanoTime();
        EmbeddingResponse response;
        try {
            response = deepInfraEmbeddingModel.call(
                    new EmbeddingRequest(texts, OpenAiEmbeddingOptions.builder().model(model).build()));
        } catch (RuntimeException e) {
            logCall(startedAt, ExternalCallOutcome.PERMANENT_FAILURE);
            OpenAIServiceException serviceException = serviceException(e);
            if (serviceException != null && ProviderAccountException.isAccountStatus(serviceException.statusCode())) {
                throw new ProviderAccountException(DeepInfraConfig.DISPLAY_NAME, serviceException.statusCode(),
                        reason(serviceException));
            }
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

    @Override
    public boolean configured() {
        return deepInfraProperties.configured();
    }

    private @Nullable OpenAIServiceException serviceException(Throwable thrown) {
        for (Throwable current = thrown; current != null; current = current.getCause()) {
            if (current instanceof OpenAIServiceException serviceException) {
                return serviceException;
            }
        }
        return null;
    }

    private String reason(OpenAIServiceException exception) {
        String message = exception.getMessage();
        String detail = message != null ? STATUS_PREFIX.matcher(message.strip()).replaceFirst("") : null;
        return ProviderErrorReasons.fromBody(jsonMapper, UNKNOWN_REASON.equals(detail) ? null : detail,
                exception.statusCode());
    }

    private void logCall(long startedAt, ExternalCallOutcome outcome) {
        externalCallLogger.logCall(DeepInfraConfig.PROVIDER, OPERATION,
                ExternalCallLogger.elapsedMillisSince(startedAt), outcome);
    }
}
