package com.sewlect.catalog.dto;

import com.sewlect.catalog.enums.AuditAttribute;

import java.util.List;

public record VocabularyResponse(
        AuditAttribute attribute,
        List<VocabularyValueResponse> values
) {
}
