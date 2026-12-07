package com.sewlect.catalog.domain;

import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.AuditCheck;

import java.util.List;
import java.util.Map;

public record AuditRunSettings(
        String model,
        Map<AuditCheck, Double> thresholds,
        Map<AuditAttribute, List<VocabularyEntry>> vocabulary
) {

    public double threshold(AuditCheck check) {
        return thresholds.getOrDefault(check, AuditCheck.DEFAULT_THRESHOLD);
    }

    public List<VocabularyEntry> vocabulary(AuditAttribute attribute) {
        return vocabulary.getOrDefault(attribute, List.of());
    }
}
