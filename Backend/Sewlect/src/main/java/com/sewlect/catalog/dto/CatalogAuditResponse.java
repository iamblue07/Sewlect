package com.sewlect.catalog.dto;

import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditReviewStatus;
import com.sewlect.catalog.enums.AuditVerdict;
import org.jspecify.annotations.Nullable;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public record CatalogAuditResponse(
        UUID auditId,
        @Nullable UUID jobId,
        AuditProductSnapshot product,
        String classifierModel,
        AuditVerdict verdict,
        AuditReviewStatus reviewStatus,
        BigDecimal score,
        Map<AuditCheck, Double> scores,
        Map<AuditCheck, Double> thresholds,
        List<AuditSuggestionResponse> suggestions,
        List<FieldChangeResponse> appliedChanges,
        @Nullable Instant reviewedAt,
        Instant createdAt
) {
}
