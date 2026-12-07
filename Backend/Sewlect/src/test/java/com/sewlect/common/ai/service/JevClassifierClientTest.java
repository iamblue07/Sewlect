package com.sewlect.common.ai.service;

import com.sewlect.common.ai.domain.JevQuestion;
import com.sewlect.common.ai.domain.JevRequest;
import com.sewlect.common.ai.domain.JevResult;
import com.sewlect.common.ai.properties.CloudflareAiProperties;
import com.sewlect.common.exception.ExternalServiceException;
import com.sewlect.common.exception.ServiceUnavailableException;
import com.sewlect.common.logging.enums.ExternalCallOutcome;
import com.sewlect.common.logging.support.ExternalCallLogger;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.test.web.client.ExpectedCount;
import org.springframework.test.web.client.MockRestServiceServer;
import org.springframework.web.client.RestClient;
import tools.jackson.databind.json.JsonMapper;

import java.time.Duration;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.content;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.method;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withStatus;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess;

class JevClassifierClientTest {

    private static final String BASE_URL = "https://cloudflare.test/client/v4";
    private static final String RUN_URL = BASE_URL + "/accounts/account-1/ai/run";
    private static final String MODEL = "typesafe/jev-1.14.0";

    private MockRestServiceServer mockServer;
    private ExternalCallLogger externalCallLogger;
    private JevClassifierClient client;

    @BeforeEach
    void setUp() {
        RestClient.Builder builder = RestClient.builder().baseUrl(BASE_URL);
        mockServer = MockRestServiceServer.bindTo(builder).build();
        externalCallLogger = mock(ExternalCallLogger.class);
        client = new JevClassifierClient(builder.build(), properties("account-1", "token-1"),
                externalCallLogger, JsonMapper.builder().build());
    }

    @Test
    void classify_notConfigured_throwsServiceUnavailableWithoutCalling() {
        RestClient.Builder builder = RestClient.builder().baseUrl(BASE_URL);
        MockRestServiceServer idleServer = MockRestServiceServer.bindTo(builder).build();
        JevClassifierClient unconfigured = new JevClassifierClient(builder.build(), properties("", ""),
                externalCallLogger, JsonMapper.builder().build());

        assertThatThrownBy(unconfigured::requireConfigured).isInstanceOf(ServiceUnavailableException.class);
        assertThatThrownBy(() -> unconfigured.classify(MODEL, request()))
                .isInstanceOf(ServiceUnavailableException.class);
        idleServer.verify();
    }

    @Test
    void classify_sendsModelAndInput_andParsesTheResultEnvelope() {
        mockServer.expect(requestTo(RUN_URL))
                .andExpect(method(HttpMethod.POST))
                .andExpect(content().json("""
                        {"model":"typesafe/jev-1.14.0",
                         "input":{"state":{"product":{"name":"Blue shirt"}},
                                  "questions":{"articleTypeFits":{"type":"noul"}}}}
                        """))
                .andRespond(withSuccess("""
                        {"success":true,"result":{"model":"typesafe/jev-1.14.0",
                          "answers":{"articleTypeFits":{"type":"noul","noul":0.82}},
                          "usage":{"input_tokens":310,"output_tokens":4}}}
                        """, MediaType.APPLICATION_JSON));

        JevResult result = client.classify(MODEL, request());

        assertThat(result.noul("articleTypeFits")).contains(0.82);
        assertThat(result.usageOrNone().inputTokens()).isEqualTo(310);
        assertThat(result.usageOrNone().outputTokens()).isEqualTo(4);
        mockServer.verify();
        verify(externalCallLogger).logCall(eq("cloudflare-ai"), eq("jev"), anyLong(), eq(ExternalCallOutcome.SUCCESS));
    }

    @Test
    void classify_acceptsAnUnwrappedResponse() {
        mockServer.expect(requestTo(RUN_URL))
                .andRespond(withSuccess("""
                        {"answers":{"articleTypeFits":{"type":"noul","noul":0.4}}}
                        """, MediaType.APPLICATION_JSON));

        JevResult result = client.classify(MODEL, request());

        assertThat(result.noul("articleTypeFits")).contains(0.4);
        assertThat(result.usageOrNone().inputTokens()).isZero();
    }

    @Test
    void classify_rateLimited_retriesAndSucceeds() {
        mockServer.expect(requestTo(RUN_URL))
                .andRespond(withStatus(HttpStatus.TOO_MANY_REQUESTS).header(HttpHeaders.RETRY_AFTER, "0"));
        mockServer.expect(requestTo(RUN_URL))
                .andRespond(withSuccess("""
                        {"result":{"answers":{"articleTypeFits":{"type":"noul","noul":0.9}}}}
                        """, MediaType.APPLICATION_JSON));

        JevResult result = client.classify(MODEL, request());

        assertThat(result.noul("articleTypeFits")).contains(0.9);
        mockServer.verify();
        verify(externalCallLogger).logCall(eq("cloudflare-ai"), eq("jev"), anyLong(),
                eq(ExternalCallOutcome.RETRYABLE_FAILURE));
    }

    @Test
    void classify_rateLimitedPastTheRetryBudget_throws() {
        mockServer.expect(ExpectedCount.times(3), requestTo(RUN_URL))
                .andRespond(withStatus(HttpStatus.TOO_MANY_REQUESTS).header(HttpHeaders.RETRY_AFTER, "0"));

        assertThatThrownBy(() -> client.classify(MODEL, request()))
                .isInstanceOf(ExternalServiceException.class)
                .hasMessageContaining("429");
        mockServer.verify();
        verify(externalCallLogger, times(2)).logCall(eq("cloudflare-ai"), eq("jev"), anyLong(),
                eq(ExternalCallOutcome.RETRYABLE_FAILURE));
    }

    @Test
    void classify_serverError_failsWithoutRetry() {
        mockServer.expect(ExpectedCount.once(), requestTo(RUN_URL))
                .andRespond(withStatus(HttpStatus.BAD_REQUEST));

        assertThatThrownBy(() -> client.classify(MODEL, request()))
                .isInstanceOf(ExternalServiceException.class)
                .hasMessageContaining("400");
        mockServer.verify();
    }

    @Test
    void classify_unsuccessfulEnvelope_throws() {
        mockServer.expect(requestTo(RUN_URL))
                .andRespond(withSuccess("""
                        {"success":false,"errors":[{"message":"bad input"}],"result":null}
                        """, MediaType.APPLICATION_JSON));

        assertThatThrownBy(() -> client.classify(MODEL, request()))
                .isInstanceOf(ExternalServiceException.class);
    }

    private static JevRequest request() {
        return new JevRequest(
                Map.of("product", Map.of("name", "Blue shirt")),
                Map.of("articleTypeFits", JevQuestion.noul("Does the type fit?", "It fits", "It does not fit")));
    }

    private static CloudflareAiProperties properties(String accountId, String token) {
        return new CloudflareAiProperties(BASE_URL, accountId, token, Duration.ofSeconds(5), Duration.ofSeconds(60),
                2, Duration.ZERO, Duration.ofSeconds(30));
    }
}
