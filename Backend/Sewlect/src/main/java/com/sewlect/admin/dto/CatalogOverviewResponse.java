package com.sewlect.admin.dto;

import com.sewlect.catalog.enums.AuditVerdict;
import io.swagger.v3.oas.annotations.media.Schema;

import java.util.Map;

public record CatalogOverviewResponse(
        long products,
        long enriched,
        long embedded,
        long missingEmbedding,
        long retired,
        long audited,
        long auditable,
        Map<AuditVerdict, Long> openAuditsByVerdict,
        @Schema(description = "Live products with a garment role and a description that have a wear profile")
        long wearProfiled,
        @Schema(description = "Live products with a garment role and a description: the wear-profile job's scope plus the profiled ones")
        long wearProfilable
) {
}
