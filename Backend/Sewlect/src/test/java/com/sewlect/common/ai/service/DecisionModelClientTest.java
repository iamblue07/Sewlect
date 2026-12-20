package com.sewlect.common.ai.service;

import com.sewlect.common.ai.domain.DecisionAnswer;
import com.sewlect.common.ai.domain.DecisionModelLimits;
import com.sewlect.common.ai.domain.DecisionQuestion;
import com.sewlect.common.ai.domain.DecisionRequest;
import com.sewlect.common.ai.domain.DecisionResult;
import com.sewlect.common.exception.ExternalServiceException;
import com.sewlect.common.exception.ProviderAccountException;
import com.sewlect.common.exception.ServiceUnavailableException;
import com.sewlect.common.logging.enums.ExternalCallOutcome;
import com.sewlect.common.logging.support.ExternalCallLogger;
import com.sewlect.support.DeepInfraTestProperties;
import com.sewlect.support.LogCapture;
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
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.junit.jupiter.api.Assertions.assertTimeoutPreemptively;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.content;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.header;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.method;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withStatus;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess;

class DecisionModelClientTest {

    private static final String URL = DeepInfraTestProperties.DECISIONS_URL;
    private static final String MODEL = DecisionModelLimits.DREX_MAX_V2;
    private static final String PRODUCT_TEXT = "A secret linen shirt description";

    private MockRestServiceServer mockServer;
    private ExternalCallLogger externalCallLogger;
    private DecisionModelClient client;
    private RestClient restClient;

    @BeforeEach
    void setUp() {
        RestClient.Builder builder = RestClient.builder();
        mockServer = MockRestServiceServer.bindTo(builder).build();
        restClient = builder.build();
        externalCallLogger = mock(ExternalCallLogger.class);
        client = new DecisionModelClient(restClient, DeepInfraTestProperties.withKey("key-1"), externalCallLogger,
                JsonMapper.builder().build());
    }

    @Test
    void decide_sendsAFlatBodyWithTheModelAndTheBearerKey() {
        mockServer.expect(requestTo(URL))
                .andExpect(method(HttpMethod.POST))
                .andExpect(header(HttpHeaders.AUTHORIZATION, "Bearer key-1"))
                .andExpect(content().json("""
                        {"model":"nace-ai/drex-max-v2",
                         "state":{"product":{"description":"A secret linen shirt description"}},
                         "questions":{"article_type":{"type":"noul","instructions":"Does the type fit?",
                                      "criteria":{"true":"It fits","false":"It does not fit"}}}}
                        """, true))
                .andRespond(withSuccess("""
                        {"model":"nace-ai/drex-max-v2",
                         "answers":{"article_type":{"type":"noul","noul":0.82}},
                         "usage":{"input_tokens":310,"output_tokens":4}}
                        """, MediaType.APPLICATION_JSON));

        DecisionResult result = client.decide(MODEL, noulRequest());

        assertThat(result.model()).isEqualTo(MODEL);
        assertThat(result.noul("article_type")).contains(0.82);
        assertThat(result.usageOrNone().inputTokens()).isEqualTo(310);
        assertThat(result.usageOrNone().outputTokens()).isEqualTo(4);
        mockServer.verify();
        verify(externalCallLogger).logCall(eq("deepinfra"), eq("decision"), anyLong(), eq(ExternalCallOutcome.SUCCESS));
    }

    @Test
    void decide_parsesAChoiceAnswerWithProbabilitiesAndConfidence() {
        mockServer.expect(requestTo(URL))
                .andRespond(withSuccess("""
                        {"model":"nace-ai/drex-max-v2",
                         "answers":{"article_type":{"type":"choice","choice":"Tshirts",
                                    "probabilities":{"Tshirts":0.91,"Shirts":0.09},"confidence":0.91}},
                         "usage":{"input_tokens":512,"output_tokens":0}}
                        """, MediaType.APPLICATION_JSON));

        DecisionResult result = client.decide(MODEL, choiceRequest(2));

        DecisionAnswer answer = result.answer("article_type").orElseThrow();
        assertThat(answer.type()).isEqualTo(DecisionQuestion.CHOICE);
        assertThat(answer.choice()).isEqualTo("Tshirts");
        assertThat(answer.confidence()).isEqualTo(0.91);
        assertThat(answer.probabilities()).containsEntry("Shirts", 0.09);
        assertThat(result.usageOrNone().outputTokens()).isZero();
    }

    @Test
    void decide_rateLimited_honoursRetryAfterAndSucceeds() {
        mockServer.expect(requestTo(URL))
                .andRespond(withStatus(HttpStatus.TOO_MANY_REQUESTS).header(HttpHeaders.RETRY_AFTER, "0"));
        mockServer.expect(requestTo(URL))
                .andRespond(withSuccess("""
                        {"answers":{"article_type":{"type":"noul","noul":0.9}}}
                        """, MediaType.APPLICATION_JSON));

        DecisionResult result = client.decide(MODEL, noulRequest());

        assertThat(result.noul("article_type")).contains(0.9);
        mockServer.verify();
        verify(externalCallLogger).logCall(eq("deepinfra"), eq("decision"), anyLong(),
                eq(ExternalCallOutcome.RETRYABLE_FAILURE));
    }

    @Test
    void decide_rateLimitedPastTwoRetries_throws() {
        mockServer.expect(ExpectedCount.times(3), requestTo(URL))
                .andRespond(withStatus(HttpStatus.TOO_MANY_REQUESTS).header(HttpHeaders.RETRY_AFTER, "0"));

        assertThatThrownBy(() -> client.decide(MODEL, noulRequest()))
                .isInstanceOf(ExternalServiceException.class)
                .isNotInstanceOf(ProviderAccountException.class)
                .hasMessageContaining("429");
        mockServer.verify();
        verify(externalCallLogger, times(2)).logCall(eq("deepinfra"), eq("decision"), anyLong(),
                eq(ExternalCallOutcome.RETRYABLE_FAILURE));
    }

    @Test
    void decide_retryAfterLongerThanTheConfiguredBackoff_isWaitedFor() {
        DecisionModelClient waiting = clientWithRetryDelays(Duration.ZERO, Duration.ofSeconds(30));
        rateLimitedOnceThenAnswered("1");
        long startedAt = System.nanoTime();

        waiting.decide(MODEL, noulRequest());

        assertThat(Duration.ofNanos(System.nanoTime() - startedAt)).isGreaterThanOrEqualTo(Duration.ofSeconds(1));
        mockServer.verify();
    }

    @Test
    void decide_retryAfterBeyondTheCeiling_isCapped() {
        DecisionModelClient capped = clientWithRetryDelays(Duration.ZERO, Duration.ofMillis(20));
        rateLimitedOnceThenAnswered("3600");

        assertTimeoutPreemptively(Duration.ofSeconds(10), () -> capped.decide(MODEL, noulRequest()));
        mockServer.verify();
    }

    private DecisionModelClient clientWithRetryDelays(Duration backoff, Duration maxRetryAfter) {
        return new DecisionModelClient(restClient,
                DeepInfraTestProperties.withRetryDelays(backoff, maxRetryAfter), externalCallLogger,
                JsonMapper.builder().build());
    }

    private void rateLimitedOnceThenAnswered(String retryAfter) {
        mockServer.expect(requestTo(URL))
                .andRespond(withStatus(HttpStatus.TOO_MANY_REQUESTS).header(HttpHeaders.RETRY_AFTER, retryAfter));
        mockServer.expect(requestTo(URL))
                .andRespond(withSuccess("""
                        {"answers":{"article_type":{"type":"noul","noul":0.9}}}
                        """, MediaType.APPLICATION_JSON));
    }

    @Test
    void decide_transientServerError_isRetried() {
        mockServer.expect(requestTo(URL)).andRespond(withStatus(HttpStatus.SERVICE_UNAVAILABLE));
        mockServer.expect(requestTo(URL))
                .andRespond(withSuccess("""
                        {"answers":{"article_type":{"type":"noul","noul":0.5}}}
                        """, MediaType.APPLICATION_JSON));

        assertThat(client.decide(MODEL, noulRequest()).noul("article_type")).contains(0.5);
        mockServer.verify();
    }

    @Test
    void decide_402_isAProviderAccountExceptionWithTheParsedReasonAndNoRetry() {
        mockServer.expect(ExpectedCount.once(), requestTo(URL))
                .andRespond(withStatus(HttpStatus.PAYMENT_REQUIRED).contentType(MediaType.APPLICATION_JSON)
                        .body("""
                                {"error":{"message":"Insufficient balance.\\nPlease top up\\u0007 your account."}}
                                """));

        assertThatThrownBy(() -> client.decide(MODEL, noulRequest()))
                .isInstanceOfSatisfying(ProviderAccountException.class, exception -> {
                    assertThat(exception.getProvider()).isEqualTo("DeepInfra");
                    assertThat(exception.getStatusCode()).isEqualTo(402);
                    assertThat(exception.getReason()).isEqualTo("Insufficient balance. Please top up your account");
                    assertThat(exception.getMessage()).isEqualTo("DeepInfra refused the call (402): Insufficient "
                            + "balance. Please top up your account. Fix the account, then resume the job.");
                });
        mockServer.verify();
        verify(externalCallLogger).logCall(eq("deepinfra"), eq("decision"), anyLong(),
                eq(ExternalCallOutcome.PERMANENT_FAILURE));
    }

    @Test
    void decide_401WithAFastApiDetail_readsTheDetail() {
        mockServer.expect(requestTo(URL))
                .andRespond(withStatus(HttpStatus.UNAUTHORIZED).contentType(MediaType.APPLICATION_JSON)
                        .body("""
                                {"detail":{"error":"Missing or invalid authorization"}}
                                """));

        assertThatThrownBy(() -> client.decide(MODEL, noulRequest()))
                .isInstanceOfSatisfying(ProviderAccountException.class, exception -> {
                    assertThat(exception.getStatusCode()).isEqualTo(401);
                    assertThat(exception.getReason()).isEqualTo("Missing or invalid authorization");
                });
    }

    @Test
    void decide_403WithALongReason_truncatesItTo300Characters() {
        String longReason = "x".repeat(400);
        mockServer.expect(requestTo(URL))
                .andRespond(withStatus(HttpStatus.FORBIDDEN).contentType(MediaType.APPLICATION_JSON)
                        .body("{\"detail\":\"" + longReason + "\"}"));

        assertThatThrownBy(() -> client.decide(MODEL, noulRequest()))
                .isInstanceOfSatisfying(ProviderAccountException.class,
                        exception -> assertThat(exception.getReason()).hasSize(300));
    }

    @Test
    void decide_refusalWithoutAReason_fallsBackToTheStatusText() {
        mockServer.expect(requestTo(URL)).andRespond(withStatus(HttpStatus.PAYMENT_REQUIRED));

        assertThatThrownBy(() -> client.decide(MODEL, noulRequest()))
                .isInstanceOfSatisfying(ProviderAccountException.class,
                        exception -> assertThat(exception.getReason()).isEqualTo("Payment Required"));
    }

    @Test
    void decide_422_isAnOrdinaryFailureNamingTheValidationMessage() {
        mockServer.expect(ExpectedCount.once(), requestTo(URL))
                .andRespond(withStatus(HttpStatus.UNPROCESSABLE_CONTENT).contentType(MediaType.APPLICATION_JSON)
                        .body("""
                                {"detail":[{"loc":["body","questions","article_type","criteria"],
                                            "msg":"List should have at most 52 items after validation",
                                            "type":"too_long","input":{"secret":"A secret linen shirt description"}}]}
                                """));

        assertThatThrownBy(() -> client.decide(MODEL, noulRequest()))
                .isInstanceOf(ExternalServiceException.class)
                .isNotInstanceOf(ProviderAccountException.class)
                .hasMessage("The judge returned HTTP 422: List should have at most 52 items after validation")
                .hasMessageNotContaining(PRODUCT_TEXT);
    }

    @Test
    void decide_responseWithoutAnswers_throws() {
        mockServer.expect(requestTo(URL)).andRespond(withSuccess("{\"model\":\"nace-ai/drex-max\"}",
                MediaType.APPLICATION_JSON));

        assertThatThrownBy(() -> client.decide(MODEL, noulRequest())).isInstanceOf(ExternalServiceException.class);
    }

    @Test
    void decide_neverLogsTheRequestText() {
        mockServer.expect(requestTo(URL))
                .andRespond(withStatus(HttpStatus.TOO_MANY_REQUESTS).header(HttpHeaders.RETRY_AFTER, "soon"));
        mockServer.expect(requestTo(URL))
                .andRespond(withSuccess("not json", MediaType.APPLICATION_JSON));

        try (LogCapture logs = LogCapture.of(DecisionModelClient.class)) {
            assertThatThrownBy(() -> client.decide(MODEL, noulRequest())).isInstanceOf(ExternalServiceException.class);

            assertThat(logs.messages()).isNotEmpty().noneMatch(message -> message.contains(PRODUCT_TEXT));
        }
    }

    @Test
    void decide_withoutAKey_isUnavailableAndSendsNothing() {
        DecisionModelClient withoutKey = new DecisionModelClient(restClient, DeepInfraTestProperties.withKey(""),
                externalCallLogger, JsonMapper.builder().build());

        assertThat(withoutKey.configured()).isFalse();
        assertThatThrownBy(() -> withoutKey.decide(MODEL, noulRequest()))
                .isInstanceOf(ServiceUnavailableException.class)
                .hasMessageContaining("DEEPINFRA_API_KEY");
        mockServer.verify();
    }

    @Test
    void decide_moreQuestionsThanTheModelAllows_failsBeforeCalling() {
        Map<String, DecisionQuestion> questions = new LinkedHashMap<>();
        IntStream.range(0, 17).forEach(i -> questions.put("q" + i, DecisionQuestion.noul("Is it?", "Yes", "No")));

        assertThatThrownBy(() -> client.decide(MODEL, new DecisionRequest(state(), questions)))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("at most 16");
        mockServer.verify();
    }

    @Test
    void decide_drexMaxV2WithMoreThan52Options_failsBeforeCalling() {
        assertThatThrownBy(() -> client.decide(MODEL, choiceRequest(53)))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("at most 52");
        mockServer.verify();
    }

    @Test
    void decide_unlistedModelWithMoreOptionsThanTheDefaultAllows_failsBeforeCalling() {
        assertThatThrownBy(() -> client.decide("example/unlisted-judge", choiceRequest(53)))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("at most 52");
        mockServer.verify();
    }

    private static DecisionRequest noulRequest() {
        return new DecisionRequest(state(),
                Map.of("article_type", DecisionQuestion.noul("Does the type fit?", "It fits", "It does not fit")));
    }

    private static DecisionRequest choiceRequest(int options) {
        Map<String, String> criteria = new LinkedHashMap<>();
        IntStream.range(0, options).forEach(i -> criteria.put("Type" + i, "The item is Type" + i + "."));
        return new DecisionRequest(state(),
                Map.of("article_type", DecisionQuestion.choice("Choose the article type.", criteria)));
    }

    private static Map<String, Object> state() {
        return Map.of("product", Map.of("description", PRODUCT_TEXT));
    }
}
