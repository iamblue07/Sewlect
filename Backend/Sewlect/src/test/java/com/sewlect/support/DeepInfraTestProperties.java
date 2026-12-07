package com.sewlect.support;

import com.sewlect.common.ai.properties.DeepInfraProperties;

import java.time.Duration;

public final class DeepInfraTestProperties {

    public static final String DECISIONS_URL = "https://api.deepinfra.test/v1/decisions";
    public static final String EMBEDDING_MODEL = "Qwen/Qwen3-Embedding-4B";
    public static final String CHAT_MODEL = "openai/gpt-oss-120b";

    private DeepInfraTestProperties() {
    }

    public static DeepInfraProperties of(String apiKey, String embeddingModel, String chatModel) {
        return new DeepInfraProperties("https://api.deepinfra.test/v1/openai", apiKey, embeddingModel, chatModel,
                "meta-llama/Llama-Guard-4-12B", "low", Duration.ofSeconds(60), Duration.ofSeconds(10), 1,
                DECISIONS_URL, 2, Duration.ZERO, Duration.ofSeconds(30));
    }

    public static DeepInfraProperties withKey(String apiKey) {
        return of(apiKey, EMBEDDING_MODEL, CHAT_MODEL);
    }
}
