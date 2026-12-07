package com.sewlect.catalog.domain;

import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditVerdict;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

public record AuditOutcome(
        Map<AuditCheck, Double> scores,
        List<AuditSuggestion> suggestions,
        AuditVerdict verdict,
        BigDecimal score,
        long inputTokens,
        long outputTokens
) {
}
