package com.sewlect.common.ai.service;

import com.sewlect.common.ai.config.DeepInfraConfig;
import com.sewlect.common.ai.domain.DecisionRequest;
import com.sewlect.common.ai.domain.DecisionResult;
import com.sewlect.common.ai.properties.DeepInfraProperties;
import com.sewlect.common.ai.support.ProviderErrorReasons;
import com.sewlect.common.exception.ExternalServiceException;
import com.sewlect.common.exception.ProviderAccountException;
import com.sewlect.common.exception.ServiceUnavailableException;
import com.sewlect.common.logging.enums.ExternalCallOutcome;
import com.sewlect.common.logging.support.ExternalCallLogger;
import com.sewlect.common.retry.support.Retries;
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
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.atomic.AtomicInteger;

@Slf4j
@Service
public class DecisionModelClient {

    private static final String OPERATION = "decision";
    private static final Set<Integer> RETRYABLE_STATUSES = Set.of(429, 502, 503, 504);
    private static final String NOT_CONFIGURED_MESSAGE = "The judge is not configured: set DEEPINFRA_API_KEY";

    private final RestClient deepInfraDecisionRestClient;
    private final DeepInfraProperties properties;
    private final ExternalCallLogger externalCallLogger;
    private final JsonMapper jsonMapper;

    public DecisionModelClient(@Qualifier("deepInfraDecisionRestClient") RestClient deepInfraDecisionRestClient,
                               DeepInfraProperties properties,
                               ExternalCallLogger externalCallLogger,
                               JsonMapper jsonMapper) {
        this.deepInfraDecisionRestClient = deepInfraDecisionRestClient;
        this.properties = properties;
        this.externalCallLogger = externalCallLogger;
        this.jsonMapper = jsonMapper;
    }

    public boolean configured() {
        return properties.configured();
    }

    public DecisionResult decide(String model, DecisionRequest request) {
        if (!configured()) {
            throw new ServiceUnavailableException(NOT_CONFIGURED_MESSAGE);
        }
        properties.decisionLimits().of(model).check(model, request);
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("model", model);
        body.put("state", request.state());
        body.put("questions", request.questions());
        AtomicInteger attempts = new AtomicInteger();
        try {
            return Retries.call(properties.decisionMaxRetries(),
                    RetryableJudgeFailure.class::isInstance,
                    (failure, retry) -> retryDelay(((RetryableJudgeFailure) failure).retryAfter, retry),
                    () -> attempt(body, attempts.getAndIncrement()));
        } catch (RetryableJudgeFailure failure) {
            if (Thread.currentThread().isInterrupted()) {
                throw new ExternalServiceException("Interrupted while waiting to retry the judge");
            }
            throw failure;
        }
    }

    private DecisionResult attempt(Map<String, Object> body, int attempt) {
        long startedAt = System.nanoTime();
        RawResponse response;
        try {
            response = send(body);
        } catch (RestClientException e) {
            logCall(startedAt, ExternalCallOutcome.PERMANENT_FAILURE);
            throw new ExternalServiceException("The judge call failed: " + e.getMessage());
        }

        int status = response.status();
        if (status >= 200 && status < 300) {
            DecisionResult result = parse(response.body());
            logCall(startedAt, result != null ? ExternalCallOutcome.SUCCESS : ExternalCallOutcome.PERMANENT_FAILURE);
            if (result == null) {
                throw new ExternalServiceException("The judge returned a response without answers");
            }
            return result;
        }
        if (ProviderAccountException.isAccountStatus(status)) {
            logCall(startedAt, ExternalCallOutcome.PERMANENT_FAILURE);
            throw new ProviderAccountException(DeepInfraConfig.DISPLAY_NAME, status,
                    ProviderErrorReasons.fromBody(jsonMapper, response.body(), status));
        }
        boolean retryable = RETRYABLE_STATUSES.contains(status);
        logCall(startedAt, retryable && attempt < properties.decisionMaxRetries()
                ? ExternalCallOutcome.RETRYABLE_FAILURE
                : ExternalCallOutcome.PERMANENT_FAILURE);
        String message = "The judge returned HTTP " + status + ": "
                + ProviderErrorReasons.fromBody(jsonMapper, response.body(), status);
        if (retryable) {
            throw new RetryableJudgeFailure(message, response.retryAfter());
        }
        throw new ExternalServiceException(message);
    }

    private RawResponse send(Map<String, Object> body) {
        return deepInfraDecisionRestClient.post()
                .uri(properties.decisionsUrl())
                .headers(headers -> headers.setBearerAuth(properties.apiKey()))
                .contentType(MediaType.APPLICATION_JSON)
                .accept(MediaType.APPLICATION_JSON)
                .body(body)
                .exchange((request, response) -> new RawResponse(
                        response.getStatusCode().value(),
                        response.getHeaders().getFirst(HttpHeaders.RETRY_AFTER),
                        new String(response.getBody().readAllBytes(), StandardCharsets.UTF_8)));
    }

    private @Nullable DecisionResult parse(String body) {
        try {
            JsonNode root = jsonMapper.readTree(body);
            if (root == null || !root.has("answers") || !root.get("answers").isObject()) {
                return null;
            }
            return jsonMapper.treeToValue(root, DecisionResult.class);
        } catch (JacksonException e) {
            log.warn("The judge returned an unparseable response: {}", e.getOriginalMessage());
            return null;
        }
    }

    private Duration retryDelay(@Nullable String retryAfter, int attempt) {
        Duration delay = properties.decisionRetryBackoff().multipliedBy(1L << attempt);
        if (retryAfter != null) {
            try {
                delay = Duration.ofSeconds(Long.parseLong(retryAfter.strip()));
            } catch (NumberFormatException e) {
                log.debug("Ignoring a non-numeric Retry-After header");
            }
        }
        Duration ceiling = properties.decisionMaxRetryAfter();
        return delay.compareTo(ceiling) > 0 ? ceiling : delay;
    }

    private void logCall(long startedAt, ExternalCallOutcome outcome) {
        externalCallLogger.logCall(DeepInfraConfig.PROVIDER, OPERATION,
                ExternalCallLogger.elapsedMillisSince(startedAt), outcome);
    }

    private record RawResponse(int status, @Nullable String retryAfter, String body) {
    }

    private static final class RetryableJudgeFailure extends ExternalServiceException {

        private final @Nullable String retryAfter;

        private RetryableJudgeFailure(String message, @Nullable String retryAfter) {
            super(message);
            this.retryAfter = retryAfter;
        }
    }
}
