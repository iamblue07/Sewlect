package com.sewlect.admin.service;

import com.sewlect.admin.dto.AdminModelsResponse;
import com.sewlect.admin.dto.AdminOverviewResponse;
import com.sewlect.admin.dto.EmbeddingShadowResponse;
import com.sewlect.admin.support.AdminHealthProbe;
import com.sewlect.catalog.domain.CatalogStats;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.service.CatalogStatsQueryService;
import com.sewlect.common.job.service.AdminJobService;
import com.sewlect.feed.properties.FeedPopularProperties;
import com.sewlect.social.domain.PopularitySummary;
import com.sewlect.social.service.PopularOutfitQueryService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.Instant;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AdminOverviewServiceTest {

    @Mock
    private CatalogStatsQueryService catalogStatsQueryService;

    @Mock
    private AdminModelService adminModelService;

    @Mock
    private AdminJobService adminJobService;

    @Mock
    private AdminHealthProbe adminHealthProbe;

    @Mock
    private PopularOutfitQueryService popularOutfitQueryService;

    private AdminOverviewService service;
    private AdminModelsResponse models;

    @BeforeEach
    void setUp() {
        service = new AdminOverviewService(catalogStatsQueryService, adminModelService, adminJobService,
                adminHealthProbe, popularOutfitQueryService, new FeedPopularProperties(2, 4));
        lenient().when(popularOutfitQueryService.summary(2)).thenReturn(new PopularitySummary(0, null));
        models = new AdminModelsResponse(List.of(), "guard",
                new EmbeddingShadowResponse(null, false, 0, 100, false, false));
        when(catalogStatsQueryService.stats()).thenReturn(new CatalogStats(100, 90, 80, 10, 3, 50, 87,
                Map.of(AuditVerdict.FIX, 7L), 40, 87));
        when(adminModelService.get()).thenReturn(models);
        when(adminJobService.findActive()).thenReturn(List.of());
    }

    @Test
    void overview_combinesCatalogModelsJobsAndHealth() {
        when(adminHealthProbe.redisUp()).thenReturn(true);
        when(adminHealthProbe.databaseSizeBytes()).thenReturn(Optional.of(1_048_576L));

        AdminOverviewResponse response = service.overview();

        assertThat(response.catalog().products()).isEqualTo(100);
        assertThat(response.catalog().missingEmbedding()).isEqualTo(10);
        assertThat(response.catalog().audited()).isEqualTo(50);
        assertThat(response.catalog().auditable()).isEqualTo(87);
        assertThat(response.catalog().openAuditsByVerdict()).containsEntry(AuditVerdict.FIX, 7L);
        assertThat(response.catalog().wearProfiled()).isEqualTo(40);
        assertThat(response.catalog().wearProfilable()).isEqualTo(87);
        assertThat(response.models()).isSameAs(models);
        assertThat(response.jobs()).isEmpty();
        assertThat(response.health().redisUp()).isTrue();
        assertThat(response.health().databaseSizeBytes()).isEqualTo(1_048_576L);
    }

    @Test
    void overview_reportsThePopularOutfitsAndTheirLastRefresh() {
        when(popularOutfitQueryService.summary(2))
                .thenReturn(new PopularitySummary(12, LocalDateTime.of(2026, 12, 19, 8, 30)));
        when(adminHealthProbe.databaseSizeBytes()).thenReturn(Optional.empty());

        AdminOverviewResponse response = service.overview();

        assertThat(response.feed().popularOutfits()).isEqualTo(12);
        assertThat(response.feed().popularityRefreshedAt()).isEqualTo(Instant.parse("2026-12-19T08:30:00Z"));
    }

    @Test
    void overview_beforeTheFirstRefresh_hasNoRefreshTime() {
        when(adminHealthProbe.databaseSizeBytes()).thenReturn(Optional.empty());

        assertThat(service.overview().feed().popularityRefreshedAt()).isNull();
    }

    @Test
    void overview_unknownDatabaseSizeAndRedisDown_areReportedNotThrown() {
        when(adminHealthProbe.redisUp()).thenReturn(false);
        when(adminHealthProbe.databaseSizeBytes()).thenReturn(Optional.empty());

        AdminOverviewResponse response = service.overview();

        assertThat(response.health().redisUp()).isFalse();
        assertThat(response.health().databaseSizeBytes()).isNull();
    }
}
