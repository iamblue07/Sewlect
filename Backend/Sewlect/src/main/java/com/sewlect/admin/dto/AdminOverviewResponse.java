package com.sewlect.admin.dto;

import com.sewlect.common.job.dto.AdminJobResponse;

import java.util.List;

public record AdminOverviewResponse(
        CatalogOverviewResponse catalog,
        AdminModelsResponse models,
        List<AdminJobResponse> jobs,
        HealthResponse health,
        FeedOverviewResponse feed
) {
}
