package com.sewlect.admin.dto;

import com.sewlect.catalog.enums.AuditVerdict;

import java.util.Map;

public record CatalogOverviewResponse(
        long products,
        long enriched,
        long embedded,
        long missingEmbedding,
        long retired,
        long audited,
        long auditable,
        Map<AuditVerdict, Long> openAuditsByVerdict
) {
}
