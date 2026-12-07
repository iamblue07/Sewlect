package com.sewlect.common.ai.service;

import com.sewlect.common.ai.config.CloudflareAiConfig;
import com.sewlect.common.ai.domain.JevRequest;
import com.sewlect.common.ai.domain.JevResult;
import com.sewlect.common.ai.properties.CloudflareAiProperties;
import com.sewlect.common.exception.ExternalServiceException;
import com.sewlect.common.exception.ServiceUnavailableException;
import com.sewlect.common.logging.enums.ExternalCallOutcome;
import com.sewlect.common.logging.support.ExternalCallLogger;
import lombok.extern.slf4j.Slf4j;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Map;
import java.util.Set;

@Slf4j
@Service
public class JevClassifierClient {

    private static final String OPERATION = "jev";
    private static final String RUN_PATH = "/accounts/{accountId}/ai/run";
    private static final Set<Integer> RETRYABLE_STATUSES = Set.of(429, 529);
    private static final String NOT_CONFIGURED_MESSAGE =
            "The classifier is not configured: set CLOUDFLARE_ACCOUNT_ID and CLOUDFLARE_AI_API_TOKEN";

    private final RestClient cloudflareAiRestClient;
    private final CloudflareAiProperties properties;
    private final ExternalCallLogger externalCallLogger;
    private final JsonMapper jsonMapper;

    public JevClassifierClient(@Qualifier("cloudflareAiRestClient") RestClient cloudflareAiRestClient,
                               CloudflareAiProperties properties,
                               ExternalCallLogger externalCallLogger,
                               JsonMapper jsonMapper) {
        this.cloudflareAiRestClient = cloudflareAiRestClient;
        this.properties = properties;
        this.externalCallLogger = externalCallLogger;
        this.jsonMapper = jsonMapper;
    }

    public void requireConfigured() {
        if (!properties.configured()) {
            throw new ServiceUnavailableException(NOT_CONFIGURED_MESSAGE);
        }
    }

    public JevResult classify(String model, JevRequest request) {
        requireConfigured();
        Map<String, Object> body = Map.of("model", model, "input", request);
        for (int attempt = 0; ; attempt++) {
            long startedAt = System.nanoTime();
            RawResponse response;
            try {
                response = send(body);
            } catch (RestClientException e) {
                logCall(startedAt, ExternalCallOutcome.PERMANENT_FAILURE);
                throw new ExternalServiceException("Jev call failed: " + e.getMessage());
            }

            if (response.status() >= 200 && response.status() < 300) {
                JevResult result = parse(response.body());
                logCall(startedAt, result != null ? ExternalCallOutcome.SUCCESS : ExternalCallOutcome.PERMANENT_FAILURE);
                if (result == null) {
                    throw new ExternalServiceException("Jev returned a response without answers");
                }
                return result;
            }

            if (RETRYABLE_STATUSES.contains(response.status()) && attempt < properties.maxRetries()) {
                logCall(startedAt, ExternalCallOutcome.RETRYABLE_FAILURE);
                pause(retryDelay(response.retryAfter(), attempt));
                continue;
            }
            logCall(startedAt, ExternalCallOutcome.PERMANENT_FAILURE);
            throw new ExternalServiceException("Jev returned HTTP " + response.status());
        }
    }

    private RawResponse send(Map<String, Object> body) {
        return cloudflareAiRestClient.post()
                .uri(RUN_PATH, properties.accountId())
                .contentType(MediaType.APPLICATION_JSON)
                .body(body)
                .exchange((request, response) -> new RawResponse(
                        response.getStatusCode().value(),
                        response.getHeaders().getFirst(HttpHeaders.RETRY_AFTER),
                        new String(response.getBody().readAllBytes(), StandardCharsets.UTF_8)));
    }

    private @Nullable JevResult parse(String body) {
        try {
            JsonNode root = jsonMapper.readTree(body);
            if (root.has("success") && !root.get("success").asBoolean()) {
                return null;
            }
            JsonNode payload = root.has("answers") ? root : root.get("result");
            if (payload == null || !payload.has("answers")) {
                return null;
            }
            return jsonMapper.treeToValue(payload, JevResult.class);
        } catch (JacksonException e) {
            log.warn("Jev returned an unparseable response: {}", e.getOriginalMessage());
            return null;
        }
    }

    private Duration retryDelay(@Nullable String retryAfter, int attempt) {
        Duration delay = properties.retryBackoff().multipliedBy(1L << attempt);
        if (retryAfter != null) {
            try {
                delay = Duration.ofSeconds(Long.parseLong(retryAfter.strip()));
            } catch (NumberFormatException e) {
                log.debug("Ignoring a non-numeric Retry-After header: {}", retryAfter);
            }
        }
        return delay.compareTo(properties.maxRetryAfter()) > 0 ? properties.maxRetryAfter() : delay;
    }

    private void pause(Duration delay) {
        if (delay.isZero() || delay.isNegative()) {
            return;
        }
        try {
            Thread.sleep(delay);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new ExternalServiceException("Interrupted while waiting to retry Jev");
        }
    }

    private void logCall(long startedAt, ExternalCallOutcome outcome) {
        externalCallLogger.logCall(CloudflareAiConfig.PROVIDER, OPERATION,
                ExternalCallLogger.elapsedMillisSince(startedAt), outcome);
    }

    private record RawResponse(int status, @Nullable String retryAfter, String body) {
    }
}
