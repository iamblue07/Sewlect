package com.sewlect.catalog.controller;

import com.sewlect.catalog.dto.AdminWearProfileResponse;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.catalog.service.AdminWearProfileService;
import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.support.WebSliceTestConfig;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(AdminWearProfileController.class)
@Import(WebSliceTestConfig.class)
@TestPropertySource(properties = {
        WebSliceTestConfig.JWT_SECRET_PROPERTY,
        WebSliceTestConfig.JWT_ACCESS_EXPIRATION_PROPERTY,
        WebSliceTestConfig.JWT_REFRESH_EXPIRATION_PROPERTY,
        WebSliceTestConfig.SUBJECT_HASH_SECRET_PROPERTY
})
class AdminWearProfileControllerTest {

    private static final String PATH = "/api/v1/admin/catalog/products/{productId}/wear-profile";

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private AdminWearProfileService wearProfileService;

    private final UUID productId = UUID.randomUUID();

    @Test
    void get_asAdmin_returnsTheFacts() throws Exception {
        when(wearProfileService.get(productId)).thenReturn(new AdminWearProfileResponse(productId, "Shirt", "Shirts",
                GarmentRole.TOP, null, List.of()));

        mockMvc.perform(get(PATH, productId).header(HttpHeaders.AUTHORIZATION, admin()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.garmentRole").value("TOP"));
    }

    @Test
    void get_asAShopper_is403() throws Exception {
        mockMvc.perform(get(PATH, productId)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + WebSliceTestConfig.accessToken()))
                .andExpect(status().isForbidden());
        verifyNoInteractions(wearProfileService);
    }

    @Test
    void get_unknownProduct_is404() throws Exception {
        when(wearProfileService.get(productId)).thenThrow(new ResourceNotFoundException("Product was not found"));

        mockMvc.perform(get(PATH, productId).header(HttpHeaders.AUTHORIZATION, admin()))
                .andExpect(status().isNotFound());
    }

    @Test
    void put_passesTheFactsAndTheAdminToTheService() throws Exception {
        UUID adminId = UUID.randomUUID();
        when(wearProfileService.update(any(), any(), any())).thenReturn(new AdminWearProfileResponse(productId,
                "Shirt", "Shirts", GarmentRole.TOP, null, List.of()));

        mockMvc.perform(put(PATH, productId)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + WebSliceTestConfig.accessToken(adminId, "ADMIN"))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"facts\": {\"WARMTH\": \"HEAVY\"}}"))
                .andExpect(status().isOk());

        verify(wearProfileService).update(productId, Map.of(WearAttribute.WARMTH, "HEAVY"), adminId);
    }

    @Test
    void put_withNoFactsOrABlankValue_is400() throws Exception {
        for (String body : List.of("{\"facts\": {}}", "{\"facts\": {\"WARMTH\": \" \"}}", "{}")) {
            mockMvc.perform(put(PATH, productId)
                            .header(HttpHeaders.AUTHORIZATION, admin())
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(body))
                    .andExpect(status().isBadRequest());
        }
        verifyNoInteractions(wearProfileService);
    }

    @Test
    void put_anUnknownAttribute_is400() throws Exception {
        mockMvc.perform(put(PATH, productId)
                        .header(HttpHeaders.AUTHORIZATION, admin())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"facts\": {\"SLEEVE\": \"LONG\"}}"))
                .andExpect(status().isBadRequest());
        verifyNoInteractions(wearProfileService);
    }

    private static String admin() {
        return "Bearer " + WebSliceTestConfig.accessToken(UUID.randomUUID(), "ADMIN");
    }
}
