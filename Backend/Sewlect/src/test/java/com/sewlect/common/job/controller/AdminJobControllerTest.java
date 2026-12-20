package com.sewlect.common.job.controller;

import com.sewlect.common.exception.FieldValidationException;
import com.sewlect.common.exception.ServiceUnavailableException;
import com.sewlect.common.job.dto.AdminJobPageResponse;
import com.sewlect.common.job.dto.JobTypeResponse;
import com.sewlect.common.job.dto.StartJobRequest;
import com.sewlect.common.job.enums.AdminJobStatus;
import com.sewlect.common.job.enums.JobUnavailableReason;
import com.sewlect.common.job.properties.AdminJobProperties;
import com.sewlect.common.job.service.AdminJobService;
import com.sewlect.support.WebSliceTestConfig;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(AdminJobController.class)
@Import({WebSliceTestConfig.class, AdminJobControllerTest.JobPropertiesConfig.class})
@TestPropertySource(properties = {
        WebSliceTestConfig.JWT_SECRET_PROPERTY,
        WebSliceTestConfig.JWT_ACCESS_EXPIRATION_PROPERTY,
        WebSliceTestConfig.JWT_REFRESH_EXPIRATION_PROPERTY,
        WebSliceTestConfig.SUBJECT_HASH_SECRET_PROPERTY,
        "spring.ai.model.chat=ollama"
})
class AdminJobControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private AdminJobService adminJobService;

    private final String token = "Bearer " + WebSliceTestConfig.accessToken(UUID.randomUUID(), "ADMIN");

    @Test
    void listTypes_reportsAvailabilityAndTheReason() throws Exception {
        when(adminJobService.listTypes()).thenReturn(List.of(
                new JobTypeResponse("CATALOG_AUDIT", "admin.job.catalogAudit", "CATALOG_AUDIT",
                        List.of("limit"), false, JobUnavailableReason.PROVIDER_NOT_CONFIGURED),
                new JobTypeResponse("CLEAR_OUTFIT_CACHE", "admin.job.clearOutfitCache", "CLEAR_OUTFIT_CACHE",
                        List.of(), true, null)));

        mockMvc.perform(get("/api/v1/admin/jobs/types").header(HttpHeaders.AUTHORIZATION, token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].available").value(false))
                .andExpect(jsonPath("$[0].unavailableReason").value("PROVIDER_NOT_CONFIGURED"))
                .andExpect(jsonPath("$[1].available").value(true))
                .andExpect(jsonPath("$[1].unavailableReason").doesNotExist());
    }

    @Test
    void list_repeatedTypeAndStatus_reachTheService() throws Exception {
        when(adminJobService.list(eq(AdminJobStatus.FAILED), eq(List.of("EMBED_MISSING", "REEMBED_ALL")), anyInt(), any()))
                .thenReturn(new AdminJobPageResponse(List.of(), 0, 20, 0, 0));

        mockMvc.perform(get("/api/v1/admin/jobs")
                        .param("status", "FAILED")
                        .param("type", "EMBED_MISSING")
                        .param("type", "REEMBED_ALL")
                        .header(HttpHeaders.AUTHORIZATION, token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items").isEmpty());

        verify(adminJobService).list(eq(AdminJobStatus.FAILED), eq(List.of("EMBED_MISSING", "REEMBED_ALL")), anyInt(), any());
    }

    @Test
    void list_withoutType_passesNoFilter() throws Exception {
        when(adminJobService.list(isNull(), isNull(), anyInt(), any())).thenReturn(new AdminJobPageResponse(List.of(), 0, 20, 0, 0));

        mockMvc.perform(get("/api/v1/admin/jobs").header(HttpHeaders.AUTHORIZATION, token))
                .andExpect(status().isOk());

        verify(adminJobService).list(isNull(), isNull(), anyInt(), any());
    }

    @Test
    void list_unknownType_is400OnTheTypeField() throws Exception {
        when(adminJobService.list(any(), eq(List.of("NOPE")), anyInt(), any()))
                .thenThrow(new FieldValidationException(Map.of("type", "contains unknown job types: NOPE")));

        mockMvc.perform(get("/api/v1/admin/jobs").param("type", "NOPE").header(HttpHeaders.AUTHORIZATION, token))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fieldErrors.type").value("contains unknown job types: NOPE"));
    }

    @Test
    void start_unavailableType_is503WithTheReason() throws Exception {
        when(adminJobService.start(any(StartJobRequest.class), any(UUID.class)))
                .thenThrow(new ServiceUnavailableException("CATALOG_AUDIT can't run: its AI provider is not "
                        + "configured: set DEEPINFRA_API_KEY (PROVIDER_NOT_CONFIGURED)"));

        mockMvc.perform(post("/api/v1/admin/jobs")
                        .header(HttpHeaders.AUTHORIZATION, token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"type\":\"CATALOG_AUDIT\"}"))
                .andExpect(status().isServiceUnavailable())
                .andExpect(jsonPath("$.status").value(503));
    }

    @TestConfiguration
    static class JobPropertiesConfig {

        @Bean
        AdminJobProperties adminJobProperties() {
            return new AdminJobProperties(Duration.ofMinutes(5), Duration.ofSeconds(30), 2, 2, 4, 20, 100, 50);
        }
    }
}
