package com.sewlect.common.security.forwarding;

import com.sewlect.support.AbstractPostgresIntegrationTest;
import com.sewlect.support.WebSliceTestConfig;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;

import java.net.http.HttpResponse;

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
        "public-api.rate-limit.per-ip-limit=2",
        "share.base-url="
})
class ForwardedHeadersDefaultIntegrationTest extends AbstractPostgresIntegrationTest {

    @LocalServerPort
    private int port;

    @Test
    void forwardedFor_isIgnoredByDefault_soEveryRequestSharesTheProxyBudget() throws Exception {
        assertThat(fromVisitor("203.0.113.30").statusCode()).isEqualTo(404);
        assertThat(fromVisitor("203.0.113.31").statusCode()).isEqualTo(404);

        assertThat(fromVisitor("203.0.113.32").statusCode()).isEqualTo(429);
    }

    private HttpResponse<String> fromVisitor(String ip) throws Exception {
        return ForwardedHeadersTestSupport.get(port, ForwardedHeadersTestSupport.MISSING_SHARE_PAGE,
                "X-Forwarded-For", ip);
    }
}
