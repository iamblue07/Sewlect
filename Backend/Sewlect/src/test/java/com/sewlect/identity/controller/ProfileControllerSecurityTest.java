package com.sewlect.identity.controller;

import com.sewlect.common.exception.FieldValidationException;
import com.sewlect.identity.dto.StyleTagResponse;
import com.sewlect.identity.dto.UserProfileResponse;
import com.sewlect.identity.dto.UserProfileUpdateRequest;
import com.sewlect.identity.enums.ClearableProfileField;
import com.sewlect.identity.enums.Sex;
import com.sewlect.identity.service.ProfileService;
import com.sewlect.support.WebSliceTestConfig;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(ProfileController.class)
@Import(WebSliceTestConfig.class)
@TestPropertySource(properties = {
        WebSliceTestConfig.JWT_SECRET_PROPERTY,
        WebSliceTestConfig.JWT_ACCESS_EXPIRATION_PROPERTY,
        WebSliceTestConfig.JWT_REFRESH_EXPIRATION_PROPERTY,
        WebSliceTestConfig.SUBJECT_HASH_SECRET_PROPERTY
})
class ProfileControllerSecurityTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private ProfileService profileService;

    @Test
    void getProfile_validToken_returns200WithMappedBody() throws Exception {
        UserProfileResponse mockResponse = new UserProfileResponse(
                null, LocalDate.of(1998, 4, 12), Sex.FEMALE, BigDecimal.valueOf(170), BigDecimal.valueOf(62),
                BigDecimal.valueOf(24.5), BigDecimal.valueOf(150), "RON",
                List.of(new StyleTagResponse(UUID.randomUUID(), "minimalist")), true, null);
        when(profileService.getProfile(any())).thenReturn(mockResponse);

        mockMvc.perform(get("/api/v1/users/me/profile")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + WebSliceTestConfig.accessToken()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.currency").value("RON"))
                .andExpect(jsonPath("$.matchCurrentSeason").value(true))
                .andExpect(jsonPath("$.styleTags[0].name").value("minimalist"));
    }

    @Test
    void updateProfile_clearList_isBoundToTheEnumAndPassedToTheService() throws Exception {
        UUID userId = UUID.randomUUID();
        when(profileService.updateProfile(eq(userId), any())).thenReturn(new UserProfileResponse(
                null, null, Sex.FEMALE, BigDecimal.valueOf(181), null, null, null, "EUR", List.of(), true, false));

        mockMvc.perform(put("/api/v1/users/me/profile")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + WebSliceTestConfig.accessToken(userId))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"heightCm": 181, "clear": ["averageBudgetPerOutfit", "birthDate"]}
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.sex").value("FEMALE"))
                .andExpect(jsonPath("$.heightCm").value(181));

        ArgumentCaptor<UserProfileUpdateRequest> captor = ArgumentCaptor.forClass(UserProfileUpdateRequest.class);
        verify(profileService).updateProfile(eq(userId), captor.capture());
        assertThat(captor.getValue().clear()).containsExactly(
                ClearableProfileField.AVERAGE_BUDGET_PER_OUTFIT, ClearableProfileField.BIRTH_DATE);
        assertThat(captor.getValue().heightCm()).isEqualByComparingTo("181");
    }

    @Test
    void updateProfile_unknownClearValue_returns400WithoutCallingTheService() throws Exception {
        mockMvc.perform(put("/api/v1/users/me/profile")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + WebSliceTestConfig.accessToken())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"clear": ["sex"]}
                                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.status").value(400));

        verifyNoInteractions(profileService);
    }

    @Test
    void updateProfile_fieldBothClearedAndSet_returns400WithAFieldError() throws Exception {
        when(profileService.updateProfile(any(), any())).thenThrow(new FieldValidationException(
                Map.of("heightCm", "can't be both cleared and set in the same request")));

        mockMvc.perform(put("/api/v1/users/me/profile")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + WebSliceTestConfig.accessToken())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"heightCm": 181, "clear": ["heightCm"]}
                                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.status").value(400))
                .andExpect(jsonPath("$.message").value("Request validation failed"))
                .andExpect(jsonPath("$.fieldErrors.heightCm").value("can't be both cleared and set in the same request"));
    }

    @Test
    void updateProfile_clearWithoutAuthorizationHeader_returns401() throws Exception {
        mockMvc.perform(put("/api/v1/users/me/profile")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"clear": ["averageBudgetPerOutfit"]}
                                """))
                .andExpect(status().isUnauthorized());

        verifyNoInteractions(profileService);
    }

    @Test
    void getProfile_missingAuthorizationHeader_returns401() throws Exception {
        mockMvc.perform(get("/api/v1/users/me/profile"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.status").value(401));
    }

    @Test
    void updateStylePreferences_validToken_returns200WithMappedList() throws Exception {
        UUID tagId = UUID.randomUUID();
        when(profileService.updateStylePreferences(any(), any()))
                .thenReturn(List.of(new StyleTagResponse(tagId, "minimalist")));

        String body = """
                {"styleTagIds": ["%s"]}
                """.formatted(tagId);

        mockMvc.perform(put("/api/v1/users/me/style-preferences")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + WebSliceTestConfig.accessToken())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].name").value("minimalist"));
    }
}