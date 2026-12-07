package com.sewlect.catalog.domain;

import com.sewlect.catalog.enums.AuditAttribute;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record AuditSuggestion(
        AuditAttribute attribute,
        @Nullable String current,
        String suggested,
        double confidence,
        @Nullable Double currentProbability,
        List<RankedOption> top
) {

    public boolean differsFromCurrent() {
        return !suggested.equals(current);
    }
}
