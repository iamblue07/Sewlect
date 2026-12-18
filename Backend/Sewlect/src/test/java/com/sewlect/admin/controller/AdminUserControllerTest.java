package com.sewlect.admin.controller;

import com.sewlect.admin.dto.AdminUserPageResponse;
import com.sewlect.admin.dto.AdminUserResponse;
import com.sewlect.admin.service.AdminUserService;
import com.sewlect.common.exception.ConflictException;
import com.sewlect.common.exception.FieldValidationException;
import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.identity.enums.Role;
import com.sewlect.support.WebSliceTestConfig;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(AdminUserController.class)
@Import(WebSliceTestConfig.class)
@TestPropertySource(properties = {
        WebSliceTestConfig.JWT_SECRET_PROPERTY,
        WebSliceTestConfig.JWT_ACCESS_EXPIRATION_PROPERTY,
        WebSliceTestConfig.JWT_REFRESH_EXPIRATION_PROPERTY,
        WebSliceTestConfig.SUBJECT_HASH_SECRET_PROPERTY,
        "spring.ai.model.chat=ollama"
})
class AdminUserControllerTest {

    private static final UUID ADMIN_ID = UUID.fromString("00000000-0000-0000-0000-00000000000a");
    private static final UUID USER_ID = UUID.fromString("00000000-0000-0000-0000-000000000001");

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private AdminUserService adminUserService;

    private final String token = "Bearer " + WebSliceTestConfig.accessToken(ADMIN_ID, "ADMIN");

    @Test
    void search_returnsThePageWithEveryField() throws Exception {
        when(adminUserService.search("ana", PageRequest.of(0, 20))).thenReturn(new AdminUserPageResponse(
                List.of(new AdminUserResponse(USER_ID, "ana@sewlect.test", "Ana", Role.PREMIUM,
                        Instant.parse("2026-12-01T09:00:00Z"), 3, true)), 0, 20, 1, 1));

        mockMvc.perform(get("/api/v1/admin/users").param("query", "ana").header(HttpHeaders.AUTHORIZATION, token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[0].id").value(USER_ID.toString()))
                .andExpect(jsonPath("$.items[0].email").value("ana@sewlect.test"))
                .andExpect(jsonPath("$.items[0].displayName").value("Ana"))
                .andExpect(jsonPath("$.items[0].role").value("PREMIUM"))
                .andExpect(jsonPath("$.items[0].createdAt").value("2026-12-01T09:00:00Z"))
                .andExpect(jsonPath("$.items[0].completedTryons").value(3))
                .andExpect(jsonPath("$.items[0].freeTryonUsed").value(true))
                .andExpect(jsonPath("$.totalElements").value(1));
    }

    @Test
    void search_withoutAQuery_listsEveryAccount() throws Exception {
        when(adminUserService.search(eq(""), any())).thenReturn(new AdminUserPageResponse(List.of(), 0, 20, 0, 0));

        mockMvc.perform(get("/api/v1/admin/users").header(HttpHeaders.AUTHORIZATION, token))
                .andExpect(status().isOk());

        verify(adminUserService).search("", PageRequest.of(0, 20));
    }

    @ParameterizedTest(name = "size {0} -> {1}")
    @CsvSource({"1, 1", "50, 50", "51, 50", "1000, 50", "0, 20", "-5, 20"})
    void search_clampsTheSize(int requested, int expected) throws Exception {
        when(adminUserService.search(eq(""), any())).thenReturn(new AdminUserPageResponse(List.of(), 0, 20, 0, 0));

        mockMvc.perform(get("/api/v1/admin/users").param("size", String.valueOf(requested))
                        .header(HttpHeaders.AUTHORIZATION, token))
                .andExpect(status().isOk());

        verify(adminUserService).search("", PageRequest.of(0, expected));
    }

    @Test
    void search_aNegativePage_isTheFirstPage() throws Exception {
        when(adminUserService.search(eq(""), any())).thenReturn(new AdminUserPageResponse(List.of(), 0, 20, 0, 0));

        mockMvc.perform(get("/api/v1/admin/users").param("page", "-3").header(HttpHeaders.AUTHORIZATION, token))
                .andExpect(status().isOk());

        verify(adminUserService).search("", PageRequest.of(0, 20));
    }

    @Test
    void changeRole_passesTheCallerAndTheRole() throws Exception {
        when(adminUserService.changeRole(ADMIN_ID, USER_ID, Role.PREMIUM)).thenReturn(new AdminUserResponse(USER_ID,
                "ana@sewlect.test", null, Role.PREMIUM, Instant.parse("2026-12-01T09:00:00Z"), 0, false));

        mockMvc.perform(put("/api/v1/admin/users/" + USER_ID + "/role")
                        .header(HttpHeaders.AUTHORIZATION, token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"role\":\"PREMIUM\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.role").value("PREMIUM"))
                .andExpect(jsonPath("$.freeTryonUsed").value(false));
    }

    @Test
    void changeRole_toAdmin_is400() throws Exception {
        when(adminUserService.changeRole(ADMIN_ID, USER_ID, Role.ADMIN))
                .thenThrow(new FieldValidationException(Map.of("role", "must be USER or PREMIUM")));

        mockMvc.perform(put("/api/v1/admin/users/" + USER_ID + "/role")
                        .header(HttpHeaders.AUTHORIZATION, token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"role\":\"ADMIN\"}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fieldErrors.role").value("must be USER or PREMIUM"));
    }

    @Test
    void changeRole_withoutARole_is400BeforeTheService() throws Exception {
        mockMvc.perform(put("/api/v1/admin/users/" + USER_ID + "/role")
                        .header(HttpHeaders.AUTHORIZATION, token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fieldErrors.role").exists());

        verifyNoInteractions(adminUserService);
    }

    @Test
    void changeRole_anUnknownRole_is400() throws Exception {
        mockMvc.perform(put("/api/v1/admin/users/" + USER_ID + "/role")
                        .header(HttpHeaders.AUTHORIZATION, token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"role\":\"GOLD\"}"))
                .andExpect(status().isBadRequest());

        verifyNoInteractions(adminUserService);
    }

    @Test
    void changeRole_anUnknownAccount_is404() throws Exception {
        when(adminUserService.changeRole(ADMIN_ID, USER_ID, Role.USER))
                .thenThrow(new ResourceNotFoundException("User not found: " + USER_ID));

        mockMvc.perform(put("/api/v1/admin/users/" + USER_ID + "/role")
                        .header(HttpHeaders.AUTHORIZATION, token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"role\":\"USER\"}"))
                .andExpect(status().isNotFound());
    }

    @Test
    void changeRole_anAdminOrTheCaller_is409() throws Exception {
        when(adminUserService.changeRole(ADMIN_ID, USER_ID, Role.USER))
                .thenThrow(new ConflictException("An ADMIN account's role can't be changed here"));

        mockMvc.perform(put("/api/v1/admin/users/" + USER_ID + "/role")
                        .header(HttpHeaders.AUTHORIZATION, token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"role\":\"USER\"}"))
                .andExpect(status().isConflict());
    }

    @Test
    void premiumRoleToken_is403() throws Exception {
        mockMvc.perform(get("/api/v1/admin/users")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer "
                                + WebSliceTestConfig.accessToken(UUID.randomUUID(), "PREMIUM")))
                .andExpect(status().isForbidden());

        verifyNoInteractions(adminUserService);
    }
}
