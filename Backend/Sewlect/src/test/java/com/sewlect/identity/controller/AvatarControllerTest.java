package com.sewlect.identity.controller;

import com.sewlect.common.exception.BadRequestException;
import com.sewlect.identity.dto.AvatarResponse;
import com.sewlect.identity.dto.PresignedUploadResponse;
import com.sewlect.identity.service.AvatarService;
import com.sewlect.support.WebSliceTestConfig;
import org.junit.jupiter.api.BeforeEach;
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

import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(AvatarController.class)
@Import(WebSliceTestConfig.class)
@TestPropertySource(properties = {
        WebSliceTestConfig.JWT_SECRET_PROPERTY,
        WebSliceTestConfig.JWT_ACCESS_EXPIRATION_PROPERTY,
        WebSliceTestConfig.JWT_REFRESH_EXPIRATION_PROPERTY,
        WebSliceTestConfig.SUBJECT_HASH_SECRET_PROPERTY
})
class AvatarControllerTest {

    private static final String BASE_PATH = "/api/v1/users/me/avatar";

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private AvatarService avatarService;

    private UUID userId;
    private String bearer;

    @BeforeEach
    void setUp() {
        userId = UUID.randomUUID();
        bearer = "Bearer " + WebSliceTestConfig.accessToken(userId, "USER");
    }

    @Test
    void uploadUrl_returnsThePresignedUrlForTheCaller() throws Exception {
        when(avatarService.generateUploadUrl(userId)).thenReturn(
                new PresignedUploadResponse("https://r2.test/upload", Instant.parse("2026-12-06T10:15:00Z")));

        mockMvc.perform(post(BASE_PATH + "/upload-url").header(HttpHeaders.AUTHORIZATION, bearer))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.uploadUrl").value("https://r2.test/upload"))
                .andExpect(jsonPath("$.expiresAt").value("2026-12-06T10:15:00Z"));
    }

    @Test
    void confirm_returnsTheAvatar() throws Exception {
        when(avatarService.confirmUpload(userId)).thenReturn(
                new AvatarResponse("https://r2.test/avatar", Instant.parse("2026-12-06T10:00:00Z")));

        mockMvc.perform(post(BASE_PATH + "/confirm").header(HttpHeaders.AUTHORIZATION, bearer))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.url").value("https://r2.test/avatar"))
                .andExpect(jsonPath("$.updatedAt").value("2026-12-06T10:00:00Z"));
    }

    @Test
    void confirm_nothingUploaded_returns400() throws Exception {
        when(avatarService.confirmUpload(userId)).thenThrow(new BadRequestException("No profile picture upload found"));

        mockMvc.perform(post(BASE_PATH + "/confirm").header(HttpHeaders.AUTHORIZATION, bearer))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.status").value(400));
    }

    @Test
    void delete_returns204() throws Exception {
        mockMvc.perform(delete(BASE_PATH).header(HttpHeaders.AUTHORIZATION, bearer))
                .andExpect(status().isNoContent());

        verify(avatarService).delete(userId);
    }

    @Test
    void withoutAToken_returns401() throws Exception {
        mockMvc.perform(post(BASE_PATH + "/upload-url")).andExpect(status().isUnauthorized());

        verifyNoInteractions(avatarService);
    }
}
