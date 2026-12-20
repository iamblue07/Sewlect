package com.sewlect.admin.controller;

import com.sewlect.admin.service.AdminModelService;
import com.sewlect.admin.service.AdminOverviewService;
import com.sewlect.admin.service.AdminUserService;
import com.sewlect.catalog.controller.AdminCatalogAuditController;
import com.sewlect.catalog.service.CatalogAuditReviewService;
import com.sewlect.catalog.service.ProductRetirementService;
import com.sewlect.common.job.controller.AdminJobController;
import com.sewlect.common.job.properties.AdminJobProperties;
import com.sewlect.common.job.service.AdminJobService;
import com.sewlect.support.WebSliceTestConfig;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.Arguments;
import org.junit.jupiter.params.provider.MethodSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Duration;
import java.util.UUID;
import java.util.stream.Stream;

import static org.mockito.Mockito.verifyNoInteractions;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.request;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest({AdminOverviewController.class, AdminModelController.class, AdminJobController.class,
        AdminCatalogAuditController.class, AdminUserController.class})
@Import({WebSliceTestConfig.class, AdminEndpointsSecurityTest.JobPropertiesConfig.class})
@TestPropertySource(properties = {
        WebSliceTestConfig.JWT_SECRET_PROPERTY,
        WebSliceTestConfig.JWT_ACCESS_EXPIRATION_PROPERTY,
        WebSliceTestConfig.JWT_REFRESH_EXPIRATION_PROPERTY,
        WebSliceTestConfig.SUBJECT_HASH_SECRET_PROPERTY,
        "spring.ai.model.chat=ollama"
})
class AdminEndpointsSecurityTest {

    private static final String ID = "00000000-0000-0000-0000-000000000001";

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private AdminOverviewService adminOverviewService;

    @MockitoBean
    private AdminModelService adminModelService;

    @MockitoBean
    private AdminJobService adminJobService;

    @MockitoBean
    private CatalogAuditReviewService catalogAuditReviewService;

    @MockitoBean
    private ProductRetirementService productRetirementService;

    @MockitoBean
    private AdminUserService adminUserService;

    @AfterEach
    void neverReachesAService() {
        verifyNoInteractions(adminOverviewService, adminModelService, adminJobService, catalogAuditReviewService,
                productRetirementService, adminUserService);
    }

    static Stream<Arguments> adminEndpoints() {
        return Stream.of(
                Arguments.of(HttpMethod.GET, "/api/v1/admin/overview", null),
                Arguments.of(HttpMethod.GET, "/api/v1/admin/models", null),
                Arguments.of(HttpMethod.PUT, "/api/v1/admin/models/CHAT", "{\"model\":\"openai/gpt-oss-120b\"}"),
                Arguments.of(HttpMethod.POST, "/api/v1/admin/models/embedding/activate", null),
                Arguments.of(HttpMethod.POST, "/api/v1/admin/models/embedding/rollback", null),
                Arguments.of(HttpMethod.DELETE, "/api/v1/admin/models/embedding/shadow", null),
                Arguments.of(HttpMethod.GET, "/api/v1/admin/jobs/types", null),
                Arguments.of(HttpMethod.POST, "/api/v1/admin/jobs", "{\"type\":\"CATALOG_AUDIT\"}"),
                Arguments.of(HttpMethod.GET, "/api/v1/admin/jobs", null),
                Arguments.of(HttpMethod.GET, "/api/v1/admin/jobs/" + ID, null),
                Arguments.of(HttpMethod.POST, "/api/v1/admin/jobs/" + ID + "/cancel", null),
                Arguments.of(HttpMethod.POST, "/api/v1/admin/jobs/" + ID + "/resume", null),
                Arguments.of(HttpMethod.GET, "/api/v1/admin/catalog/audits", null),
                Arguments.of(HttpMethod.GET, "/api/v1/admin/catalog/audits/" + ID, null),
                Arguments.of(HttpMethod.GET, "/api/v1/admin/catalog/vocabulary/ARTICLE_TYPE", null),
                Arguments.of(HttpMethod.POST, "/api/v1/admin/catalog/audits/" + ID + "/apply",
                        "{\"changes\":{\"ARTICLE_TYPE\":\"Shirts\"}}"),
                Arguments.of(HttpMethod.POST, "/api/v1/admin/catalog/audits/" + ID + "/revert", null),
                Arguments.of(HttpMethod.POST, "/api/v1/admin/catalog/audits/" + ID + "/retire", null),
                Arguments.of(HttpMethod.POST, "/api/v1/admin/catalog/audits/" + ID + "/dismiss", null),
                Arguments.of(HttpMethod.POST, "/api/v1/admin/catalog/audits/" + ID + "/reopen", null),
                Arguments.of(HttpMethod.GET, "/api/v1/admin/catalog/audits/bulk-preview?minConfidence=0.9", null),
                Arguments.of(HttpMethod.GET, "/api/v1/admin/catalog/audits/bulk-retire-preview?maxScore=0.2", null),
                Arguments.of(HttpMethod.POST, "/api/v1/admin/catalog/products/" + ID + "/restore", null),
                Arguments.of(HttpMethod.GET, "/api/v1/admin/users?query=ana", null),
                Arguments.of(HttpMethod.PUT, "/api/v1/admin/users/" + ID + "/role", "{\"role\":\"PREMIUM\"}"));
    }

    @ParameterizedTest(name = "{0} {1}")
    @MethodSource("adminEndpoints")
    void userRoleToken_returns403(HttpMethod method, String path, String body) throws Exception {
        var builder = request(method, path)
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + WebSliceTestConfig.accessToken(UUID.randomUUID(), "USER"));
        if (body != null) {
            builder.contentType(MediaType.APPLICATION_JSON).content(body);
        }

        mockMvc.perform(builder)
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.status").value(403));
    }

    @ParameterizedTest(name = "{0} {1}")
    @MethodSource("adminEndpoints")
    void noToken_returns401(HttpMethod method, String path, String body) throws Exception {
        var builder = request(method, path);
        if (body != null) {
            builder.contentType(MediaType.APPLICATION_JSON).content(body);
        }

        mockMvc.perform(builder).andExpect(status().isUnauthorized());
    }

    @TestConfiguration
    static class JobPropertiesConfig {

        @Bean
        AdminJobProperties adminJobProperties() {
            return new AdminJobProperties(Duration.ofMinutes(5), Duration.ofSeconds(30), 2, 2, 4, 20, 100, 50);
        }
    }
}
