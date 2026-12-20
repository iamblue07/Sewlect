package com.sewlect.common.ai.support;

import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;

import static org.assertj.core.api.Assertions.assertThat;

class ProviderErrorReasonsTest {

    private final JsonMapper jsonMapper = JsonMapper.builder().build();

    @Test
    void openAiStyleEnvelope_readsTheErrorMessage() {
        assertThat(ProviderErrorReasons.fromBody(jsonMapper, "{\"error\":{\"message\":\"Insufficient balance\"}}", 402))
                .isEqualTo("Insufficient balance");
    }

    @Test
    void plainErrorString_isTheReason() {
        assertThat(ProviderErrorReasons.fromBody(jsonMapper, "{\"error\":\"Account suspended\"}", 403))
                .isEqualTo("Account suspended");
    }

    @Test
    void validationDetails_joinTheirMessagesAndSkipTheInput() {
        String body = """
                {"detail":[{"loc":["body"],"msg":"first problem","input":"request text"},
                           {"loc":["body"],"msg":"second problem","input":"request text"}]}
                """;

        assertThat(ProviderErrorReasons.fromBody(jsonMapper, body, 422)).isEqualTo("first problem; second problem");
    }

    @Test
    void plainTextBody_isTheReason() {
        assertThat(ProviderErrorReasons.fromBody(jsonMapper, "Payment required for this model", 402))
                .isEqualTo("Payment required for this model");
    }

    @Test
    void htmlOrEmptyOrUnreadableBody_fallsBackToTheStatusText() {
        assertThat(ProviderErrorReasons.fromBody(jsonMapper, "<html><body>402</body></html>", 402))
                .isEqualTo("Payment Required");
        assertThat(ProviderErrorReasons.fromBody(jsonMapper, "  ", 401)).isEqualTo("Unauthorized");
        assertThat(ProviderErrorReasons.fromBody(jsonMapper, "{broken", 403)).isEqualTo("Forbidden");
        assertThat(ProviderErrorReasons.fromBody(jsonMapper, "{\"other\":1}", 599)).isEqualTo("HTTP 599");
    }

    @Test
    void sanitize_stripsControlCharactersTrailingPeriodsAndTruncates() {
        assertThat(ProviderErrorReasons.sanitize("line one\r\nline\ttwo\u0000.", "fallback")).isEqualTo("line one line two");
        assertThat(ProviderErrorReasons.sanitize("y".repeat(500), "fallback")).hasSize(ProviderErrorReasons.MAX_LENGTH);
        assertThat(ProviderErrorReasons.sanitize(" \u0007 ", "fallback")).isEqualTo("fallback");
    }
}
