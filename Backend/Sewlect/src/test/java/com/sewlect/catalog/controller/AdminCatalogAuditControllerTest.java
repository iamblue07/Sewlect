package com.sewlect.catalog.controller;

import com.sewlect.catalog.dto.AuditProductSnapshot;
import com.sewlect.catalog.dto.CatalogAuditResponse;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditReviewStatus;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.service.CatalogAuditReviewService;
import com.sewlect.catalog.service.ProductRetirementService;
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

import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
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
                "nace-ai/drex-max", AuditVerdict.REVIEW,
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
}
