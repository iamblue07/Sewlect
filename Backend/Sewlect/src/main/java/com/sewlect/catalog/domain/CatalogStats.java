package com.sewlect.catalog.domain;

import com.sewlect.catalog.enums.AuditVerdict;

import java.util.Map;

public record CatalogStats(
        long products,
        long enriched,
        long embedded,
        long missingEmbedding,
        long retired,
        long audited,
        long auditable,
        Map<AuditVerdict, Long> openAuditsByVerdict,
        long wearProfiled,
        long wearProfilable
) {
}
