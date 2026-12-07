package com.sewlect.common.job.dto;

import java.util.List;

public record AdminJobPageResponse(
        List<AdminJobResponse> items,
        int page,
        int size,
        long totalElements,
        int totalPages
) {
}
