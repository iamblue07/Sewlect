package com.sewlect.catalog.dto;

import java.util.List;

public record CatalogAuditPageResponse(
        List<CatalogAuditResponse> items,
        int page,
        int size,
        long totalElements,
        int totalPages
) {
}
