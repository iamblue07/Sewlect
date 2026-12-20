package com.sewlect.admin.service;

import com.sewlect.admin.dto.AdminOverviewResponse;
import com.sewlect.admin.dto.CatalogOverviewResponse;
import com.sewlect.admin.dto.FeedOverviewResponse;
import com.sewlect.admin.dto.HealthResponse;
import com.sewlect.admin.support.AdminHealthProbe;
import com.sewlect.catalog.domain.CatalogStats;
import com.sewlect.catalog.service.CatalogStatsQueryService;
import com.sewlect.common.job.service.AdminJobService;
import com.sewlect.common.time.support.UtcInstants;
import com.sewlect.feed.properties.FeedPopularProperties;
import com.sewlect.social.domain.PopularitySummary;
import com.sewlect.social.service.PopularOutfitQueryService;
import lombok.AllArgsConstructor;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
@EnableConfigurationProperties(FeedPopularProperties.class)
public class AdminOverviewService {

    private final CatalogStatsQueryService catalogStatsQueryService;
    private final AdminModelService adminModelService;
    private final AdminJobService adminJobService;
    private final AdminHealthProbe adminHealthProbe;
    private final PopularOutfitQueryService popularOutfitQueryService;
    private final FeedPopularProperties feedPopularProperties;

    public AdminOverviewResponse overview() {
        CatalogStats stats = catalogStatsQueryService.stats();
        CatalogOverviewResponse catalog = new CatalogOverviewResponse(stats.products(), stats.enriched(),
                stats.embedded(), stats.missingEmbedding(), stats.retired(), stats.audited(),
                stats.auditable(), stats.openAuditsByVerdict(), stats.wearProfiled(), stats.wearProfilable());
        HealthResponse health = new HealthResponse(adminHealthProbe.redisUp(),
                adminHealthProbe.databaseSizeBytes().orElse(null));
        PopularitySummary popularity = popularOutfitQueryService.summary(feedPopularProperties.minLikes());
        FeedOverviewResponse feed = new FeedOverviewResponse(popularity.popularOutfits(),
                UtcInstants.fromUtc(popularity.refreshedAt()));
        return new AdminOverviewResponse(catalog, adminModelService.get(), adminJobService.findActive(), health, feed);
    }
}
