package com.sewlect.feed.service;

import com.sewlect.common.ratelimit.RateLimiter;
import com.sewlect.feed.properties.FeedProperties;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.Duration;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class FeedSeasonResetServiceTest {

    private static final int RESET_BUDGET = 20;

    @Mock
    private FeedEntryPersistenceService feedEntryPersistenceService;

    @Mock
    private RateLimiter rateLimiter;

    private FeedSeasonResetService service;
    private final UUID userId = UUID.randomUUID();

    @BeforeEach
    void setUp() {
        service = new FeedSeasonResetService(feedEntryPersistenceService,
                new FeedProperties(20, 30, 300000, RESET_BUDGET, 60), rateLimiter);
    }

    @Test
    void seasonPreferenceChanged_withBudgetLeft_dropsTheUnseenFeed() {
        when(rateLimiter.tryConsume(userId.toString(), FeedGenerationService.RESET_OPERATION_KEY, RESET_BUDGET,
                Duration.ofHours(1))).thenReturn(true);

        assertThat(service.seasonPreferenceChanged(userId)).isTrue();
        verify(feedEntryPersistenceService).deleteUnseen(userId);
    }

    @Test
    void seasonPreferenceChanged_withTheSharedResetBudgetSpent_keepsTheFeed() {
        when(rateLimiter.tryConsume(userId.toString(), FeedGenerationService.RESET_OPERATION_KEY, RESET_BUDGET,
                Duration.ofHours(1))).thenReturn(false);

        assertThat(service.seasonPreferenceChanged(userId)).isFalse();
        verifyNoInteractions(feedEntryPersistenceService);
    }
}
