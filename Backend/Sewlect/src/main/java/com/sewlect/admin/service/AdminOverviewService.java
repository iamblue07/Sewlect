package com.sewlect.admin.service;

import com.sewlect.admin.dto.AdminOverviewResponse;
import com.sewlect.admin.dto.CatalogOverviewResponse;
import com.sewlect.admin.dto.HealthResponse;
import com.sewlect.admin.support.AdminHealthProbe;
import com.sewlect.catalog.domain.CatalogStats;
import com.sewlect.catalog.service.CatalogStatsQueryService;
import com.sewlect.common.job.service.AdminJobService;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
public class AdminOverviewService {

    private final CatalogStatsQueryService catalogStatsQueryService;
    private final AdminModelService adminModelService;
    private final AdminJobService adminJobService;
    private final AdminHealthProbe adminHealthProbe;

    public AdminOverviewResponse overview() {
        CatalogStats stats = catalogStatsQueryService.stats();
        CatalogOverviewResponse catalog = new CatalogOverviewResponse(stats.products(), stats.enriched(),
                stats.embedded(), stats.missingEmbedding(), stats.retired(), stats.audited(),
                stats.auditable(), stats.openAuditsByVerdict(), stats.wearProfiled(), stats.wearProfilable());
        HealthResponse health = new HealthResponse(adminHealthProbe.redisUp(),
                adminHealthProbe.databaseSizeBytes().orElse(null));
        return new AdminOverviewResponse(catalog, adminModelService.get(), adminJobService.findActive(), health);
    }
}
