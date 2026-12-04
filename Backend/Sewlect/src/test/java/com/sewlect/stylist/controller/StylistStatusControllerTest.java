package com.sewlect.stylist.controller;

import com.sewlect.stylist.service.StylistGuardrailService;
import com.sewlect.support.WebSliceTestConfig;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Instant;
import java.util.UUID;

import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(StylistStatusController.class)
@Import(WebSliceTestConfig.class)
@TestPropertySource(properties = {
        WebSliceTestConfig.JWT_SECRET_PROPERTY,
        WebSliceTestConfig.JWT_ACCESS_EXPIRATION_PROPERTY,
        WebSliceTestConfig.JWT_REFRESH_EXPIRATION_PROPERTY,
        WebSliceTestConfig.SUBJECT_HASH_SECRET_PROPERTY
})
class StylistStatusControllerTest {

    private static final String PATH = "/api/v1/stylist/status";

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private StylistGuardrailService stylistGuardrailService;

    @Test
    void getStylistStatus_missingAuthorizationHeader_returns401() throws Exception {
        mockMvc.perform(get(PATH)).andExpect(status().isUnauthorized());

        verifyNoInteractions(stylistGuardrailService);
    }

    @Test
    void getStylistStatus_pausedAccount_returnsTheEndOfThePauseForTheJwtSubject() throws Exception {
        UUID userId = UUID.randomUUID();
        when(stylistGuardrailService.pausedUntil(userId)).thenReturn(Instant.parse("2026-01-16T10:00:00Z"));

        mockMvc.perform(get(PATH).header(HttpHeaders.AUTHORIZATION, bearer(userId)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.pausedUntil").value("2026-01-16T10:00:00Z"));
    }

    @Test
    void getStylistStatus_activeAccount_returnsNoPause() throws Exception {
        UUID userId = UUID.randomUUID();

        mockMvc.perform(get(PATH).header(HttpHeaders.AUTHORIZATION, bearer(userId)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.pausedUntil").doesNotExist());
    }

    private String bearer(UUID userId) {
        return "Bearer " + WebSliceTestConfig.accessToken(userId);
    }
}
