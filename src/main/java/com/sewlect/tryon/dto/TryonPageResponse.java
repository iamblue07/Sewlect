package com.sewlect.tryon.dto;

import java.util.List;

public record TryonPageResponse(
        List<TryonSummaryResponse> items,
        int page,
        int size,
        long totalElements,
        int totalPages
) {
}
