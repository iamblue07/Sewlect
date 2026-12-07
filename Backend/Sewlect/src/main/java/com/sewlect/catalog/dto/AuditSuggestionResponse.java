package com.sewlect.catalog.dto;

import com.sewlect.catalog.enums.AuditAttribute;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record AuditSuggestionResponse(
        AuditAttribute attribute,
        @Nullable String current,
        String suggested,
        double confidence,
        @Nullable Double currentProbability,
        boolean differsFromCurrent,
        List<RankedOptionResponse> top
) {
}
