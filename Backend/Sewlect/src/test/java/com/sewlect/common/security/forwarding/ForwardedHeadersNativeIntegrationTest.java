package com.sewlect.common.security.forwarding;

import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.outfit.dto.PublicOutfitItemResponse;
import com.sewlect.outfit.dto.PublicOutfitResponse;
import com.sewlect.outfit.service.PublicOutfitQueryService;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import com.sewlect.support.WebSliceTestConfig;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.test.context.bean.override.mockito.MockitoBean;

import java.math.BigDecimal;
import java.net.http.HttpResponse;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.when;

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
        "share.base-url=",
        "share.android.sha256-fingerprints=AA:BB:CC",
        "server.forward-headers-strategy=native"
})
class ForwardedHeadersNativeIntegrationTest extends AbstractPostgresIntegrationTest {

    @LocalServerPort
    private int port;

    @MockitoBean
    private PublicOutfitQueryService publicOutfitQueryService;

    @Test
    void forwardedFor_givesEachVisitorTheirOwnRateLimitBudget() throws Exception {
        String first = "203.0.113.10";
        String second = "203.0.113.11";

        assertThat(fromVisitor(first).statusCode()).isEqualTo(404);
        assertThat(fromVisitor(first).statusCode()).isEqualTo(404);

        assertThat(fromVisitor(second).statusCode()).isEqualTo(404);
        assertThat(fromVisitor(first).statusCode()).isEqualTo(429);
    }

    @Test
    void forwardedProtoHttps_makesTheSharePageLinkHttps() throws Exception {
        UUID id = UUID.randomUUID();
        stubOutfit(id);

        HttpResponse<String> response = ForwardedHeadersTestSupport.get(port, "/o/" + id,
                "X-Forwarded-For", "203.0.113.20", "X-Forwarded-Proto", "https");

        assertThat(response.statusCode()).isEqualTo(200);
        assertThat(response.body()).contains("property=\"og:url\" content=\"https://localhost/o/" + id + "\"");
    }

    @Test
    void head_onTheRealServer_answersLikeGetWithoutABody() throws Exception {
        UUID id = UUID.randomUUID();
        UUID unknown = UUID.randomUUID();
        stubOutfit(id);
        when(publicOutfitQueryService.getPublicView(unknown)).thenThrow(new ResourceNotFoundException("Outfit not found"));

        HttpResponse<String> get = ForwardedHeadersTestSupport.get(port, "/o/" + id, "X-Forwarded-For", "203.0.113.40");
        HttpResponse<String> head = ForwardedHeadersTestSupport.head(port, "/o/" + id, "X-Forwarded-For", "203.0.113.41");
        HttpResponse<String> missing = ForwardedHeadersTestSupport.head(port, "/o/" + unknown,
                "X-Forwarded-For", "203.0.113.42");
        HttpResponse<String> assetLinks = ForwardedHeadersTestSupport.head(port, "/.well-known/assetlinks.json");

        assertThat(head.statusCode()).isEqualTo(200);
        assertThat(head.body()).isEmpty();
        assertThat(head.headers().firstValue("Content-Type")).isEqualTo(get.headers().firstValue("Content-Type"));
        assertThat(missing.statusCode()).isEqualTo(404);
        assertThat(missing.body()).isEmpty();
        assertThat(assetLinks.statusCode()).isEqualTo(200);
        assertThat(assetLinks.body()).isEmpty();
        assertThat(assetLinks.headers().firstValue("Content-Type")).hasValueSatisfying(type -> assertThat(type).startsWith("application/json"));
    }

    private void stubOutfit(UUID id) {
        when(publicOutfitQueryService.getPublicView(id)).thenReturn(new PublicOutfitResponse(id, new BigDecimal("10"), 0L,
                List.of(new PublicOutfitItemResponse(UUID.randomUUID(), "Tee", null, new BigDecimal("10"), GarmentRole.TOP, true))));
    }

    private HttpResponse<String> fromVisitor(String ip) throws Exception {
        return ForwardedHeadersTestSupport.get(port, ForwardedHeadersTestSupport.MISSING_SHARE_PAGE,
                "X-Forwarded-For", ip);
    }
}
