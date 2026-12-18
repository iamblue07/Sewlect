package com.sewlect.catalog.controller;

import com.sewlect.catalog.dto.AuditProductSnapshot;
import com.sewlect.catalog.dto.BulkRetirePreviewResponse;
import com.sewlect.catalog.dto.CatalogAuditResponse;
import com.sewlect.catalog.dto.FieldChangeResponse;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditReviewStatus;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.enums.CatalogField;
import com.sewlect.catalog.enums.FieldChangeSource;
import com.sewlect.catalog.service.CatalogAuditReviewService;
import com.sewlect.catalog.service.ProductRetirementService;
import com.sewlect.common.exception.FieldValidationException;
import com.sewlect.support.WebSliceTestConfig;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.nullValue;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(AdminCatalogAuditController.class)
@Import(WebSliceTestConfig.class)
@TestPropertySource(properties = {
        WebSliceTestConfig.JWT_SECRET_PROPERTY,
        WebSliceTestConfig.JWT_ACCESS_EXPIRATION_PROPERTY,
        WebSliceTestConfig.JWT_REFRESH_EXPIRATION_PROPERTY,
        WebSliceTestConfig.SUBJECT_HASH_SECRET_PROPERTY
})
class AdminCatalogAuditControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private CatalogAuditReviewService reviewService;

    @MockitoBean
    private ProductRetirementService productRetirementService;

    @Test
    void getAudit_sendsUtcDatesAndUppercaseCheckNames() throws Exception {
        UUID auditId = UUID.randomUUID();
        AuditProductSnapshot product = new AuditProductSnapshot(UUID.randomUUID(), "Linen shirt", null, "A shirt",
                new BigDecimal("39.90"), "EUR", null, false, "Men", "Shirts", "White", "Casual", Instant.parse("2026-12-06T10:00:00Z"));
        when(reviewService.get(auditId)).thenReturn(new CatalogAuditResponse(auditId, null, product,
                "nace-ai/drex-max-v2", AuditVerdict.REVIEW,
                AuditReviewStatus.DISMISSED, new BigDecimal("0.3100"),
                Map.of(AuditCheck.GENDER, 0.31), Map.of(AuditCheck.GENDER, 0.4), List.of(), List.of(),
                Instant.parse("2026-12-06T11:30:00Z"), Instant.parse("2026-12-06T10:00:00Z")));

        mockMvc.perform(get("/api/v1/admin/catalog/audits/{id}", auditId)
                        .header(HttpHeaders.AUTHORIZATION,
                                "Bearer " + WebSliceTestConfig.accessToken(UUID.randomUUID(), "ADMIN")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.createdAt").value("2026-12-06T10:00:00Z"))
                .andExpect(jsonPath("$.product.auditedAt").value("2026-12-06T10:00:00Z"))
                .andExpect(jsonPath("$.reviewedAt").value("2026-12-06T11:30:00Z"))
                .andExpect(jsonPath("$.thresholds.GENDER").value(0.4))
                .andExpect(jsonPath("$.scores.GENDER").value(0.31));
    }

    @Test
    void getAudit_sendsTheSourceOfEachAppliedChangeAndNullForOldRows() throws Exception {
        UUID auditId = UUID.randomUUID();
        AuditProductSnapshot product = new AuditProductSnapshot(UUID.randomUUID(), "Linen shirt", null, "A shirt",
                new BigDecimal("39.90"), "EUR", null, false, "Men", "Shirts", "White", "Casual", null);
        when(reviewService.get(auditId)).thenReturn(new CatalogAuditResponse(auditId, null, product,
                "nace-ai/drex-max-v2", AuditVerdict.FIX, AuditReviewStatus.APPLIED, new BigDecimal("0.3100"),
                Map.of(), Map.of(), List.of(), List.of(
                        new FieldChangeResponse(CatalogField.BASE_COLOUR, "White", "Blue", FieldChangeSource.SUGGESTED),
                        new FieldChangeResponse(CatalogField.USAGE, "Casual", "Formal", FieldChangeSource.MANUAL),
                        new FieldChangeResponse(CatalogField.GENDER, "Men", "Unisex", null)),
                null, Instant.parse("2026-12-06T10:00:00Z")));

        mockMvc.perform(get("/api/v1/admin/catalog/audits/{id}", auditId).header(HttpHeaders.AUTHORIZATION, admin()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.appliedChanges[0].source").value("SUGGESTED"))
                .andExpect(jsonPath("$.appliedChanges[1].source").value("MANUAL"))
                .andExpect(jsonPath("$.appliedChanges[2].source").value(nullValue()));
    }

    @Test
    void bulkRetirePreview_returnsTheCandidateCount() throws Exception {
        when(reviewService.bulkRetirePreview(0.2)).thenReturn(new BulkRetirePreviewResponse(0.2, 7));

        mockMvc.perform(get("/api/v1/admin/catalog/audits/bulk-retire-preview").param("maxScore", "0.2")
                        .header(HttpHeaders.AUTHORIZATION, admin()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.maxScore").value(0.2))
                .andExpect(jsonPath("$.audits").value(7));
    }

    @Test
    void bulkRetirePreview_maxScoreOutOfRange_is400WithAFieldError() throws Exception {
        when(reviewService.bulkRetirePreview(1.5))
                .thenThrow(new FieldValidationException(Map.of("maxScore", "must be between 0 and 1")));

        mockMvc.perform(get("/api/v1/admin/catalog/audits/bulk-retire-preview").param("maxScore", "1.5")
                        .header(HttpHeaders.AUTHORIZATION, admin()))
                .andExpect(status().isBadRequest())
                .andExpect(content().string(containsString("maxScore")));
    }

    @Test
    void bulkRetirePreview_isForAdminsOnly() throws Exception {
        mockMvc.perform(get("/api/v1/admin/catalog/audits/bulk-retire-preview").param("maxScore", "0.2")
                        .header(HttpHeaders.AUTHORIZATION,
                                "Bearer " + WebSliceTestConfig.accessToken(UUID.randomUUID(), "USER")))
                .andExpect(status().isForbidden());
        verifyNoInteractions(reviewService);
    }

    private static String admin() {
        return "Bearer " + WebSliceTestConfig.accessToken(UUID.randomUUID(), "ADMIN");
    }
}
