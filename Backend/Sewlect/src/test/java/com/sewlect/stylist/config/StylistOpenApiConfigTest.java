package com.sewlect.stylist.config;

import com.sewlect.support.AbstractPostgresIntegrationTest;
import com.sewlect.support.WebSliceTestConfig;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.web.client.RestClient;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT, properties = {
        "spring.ai.model.chat=none",
        "spring.ai.model.embedding=none",
        WebSliceTestConfig.JWT_SECRET_PROPERTY,
        WebSliceTestConfig.SUBJECT_HASH_SECRET_PROPERTY,
        "r2.endpoint=https://r2.test.invalid",
        "r2.access-key-id=test",
        "r2.secret-access-key=test",
        "r2.bucket=test",
        "fashn.api-key=test",
        "deepinfra.api-key=test",
        "common.redis.enabled=false",
        "common.cache.enabled=false",
        "management.health.redis.enabled=false",
        "stylist.max-message-length=500"
})
class StylistOpenApiConfigTest extends AbstractPostgresIntegrationTest {

    @LocalServerPort
    private int port;

    @ParameterizedTest
    @CsvSource({"SendMessageRequest, content", "StartConversationRequest, message"})
    void theServedSpec_carriesTheConfiguredMessageLength(String schema, String field) {
        String spec = RestClient.create("http://localhost:" + port).get().uri("/v3/api-docs").retrieve()
                .body(String.class);

        JsonNode property = JsonMapper.builder().build().readTree(spec)
                .path("components").path("schemas").path(schema).path("properties").path(field);

        assertThat(property.path("maxLength").asInt()).isEqualTo(500);
    }
}
