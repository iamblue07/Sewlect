package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.AuditRunSettings;
import com.sewlect.catalog.domain.AuditSuggestion;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditVerdict;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Collection;
import java.util.List;
import java.util.Map;

@Component
public class AuditVerdictResolver {

    // Matches the scale of the score columns in the schema.
    public static final int SCORE_SCALE = 4;

    public AuditVerdict resolve(Map<AuditCheck, Double> scores, Collection<AuditCheck> lowChecks,
                                List<AuditSuggestion> suggestions, AuditRunSettings settings) {
        if (isLow(scores, AuditCheck.SINGLE_ITEM, settings)) {
            return AuditVerdict.RETIRE;
        }
        if (suggestions.stream().anyMatch(AuditSuggestion::differsFromCurrent)) {
            return AuditVerdict.FIX;
        }
        if (!lowChecks.isEmpty()) {
            return AuditVerdict.REVIEW;
        }
        return AuditVerdict.OK;
    }

    public boolean isLow(Map<AuditCheck, Double> scores, AuditCheck check, AuditRunSettings settings) {
        return isLow(scores, settings.thresholds(), check);
    }

    public boolean isLow(Map<AuditCheck, Double> scores, Map<AuditCheck, Double> thresholds, AuditCheck check) {
        Double score = scores.get(check);
        return score != null && score < thresholds.getOrDefault(check, AuditCheck.DEFAULT_THRESHOLD);
    }

    public BigDecimal score(Map<AuditCheck, Double> scores) {
        double lowest = scores.values().stream().mapToDouble(Double::doubleValue).min().orElse(1.0);
        return BigDecimal.valueOf(lowest).setScale(SCORE_SCALE, RoundingMode.HALF_UP);
    }
}
