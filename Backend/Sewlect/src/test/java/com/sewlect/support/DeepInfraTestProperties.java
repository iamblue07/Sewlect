package com.sewlect.support;

import com.sewlect.common.ai.domain.DecisionModelLimits;
import com.sewlect.common.ai.properties.DeepInfraProperties;

import java.time.Duration;
import java.util.Map;

public final class DeepInfraTestProperties {

    public static final String DECISIONS_URL = "https://api.deepinfra.test/v1/decisions";
    public static final String EMBEDDING_MODEL = "Qwen/Qwen3-Embedding-4B";
    public static final String CHAT_MODEL = "openai/gpt-oss-120b";

    private DeepInfraTestProperties() {
    }

    public static DeepInfraProperties of(String apiKey, String embeddingModel, String chatModel) {
        return new DeepInfraProperties("https://api.deepinfra.test/v1/openai", apiKey, embeddingModel, chatModel,
                "meta-llama/Llama-Guard-4-12B", "low", Duration.ofSeconds(60), Duration.ofSeconds(10), 1,
                DECISIONS_URL, 2, Duration.ZERO, Duration.ofSeconds(30), Duration.ofSeconds(5), 20, 0.0, limits());
    }

    public static DeepInfraProperties.DecisionLimits limits() {
        DecisionModelLimits standard = new DecisionModelLimits(16, 52);
        return new DeepInfraProperties.DecisionLimits(standard, Map.of(DecisionModelLimits.DREX_MAX_V2, standard));
    }

    public static DeepInfraProperties withRetryDelays(Duration backoff, Duration maxRetryAfter) {
        return new DeepInfraProperties("https://api.deepinfra.test/v1/openai", "key-1", EMBEDDING_MODEL, CHAT_MODEL,
                "meta-llama/Llama-Guard-4-12B", "low", Duration.ofSeconds(60), Duration.ofSeconds(10), 1,
                DECISIONS_URL, 2, backoff, maxRetryAfter, Duration.ofSeconds(5), 20, 0.0, limits());
    }

    public static DeepInfraProperties withKey(String apiKey) {
        return of(apiKey, EMBEDDING_MODEL, CHAT_MODEL);
    }
}
