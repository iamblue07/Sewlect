package com.sewlect.catalog.dto;

public record BulkApplyPreviewResponse(
        double minConfidence,
        long audits,
        long changes
) {
}
