package com.sewlect.feed.service;

import com.sewlect.common.ratelimit.RateLimitPolicy;
import com.sewlect.common.ratelimit.RateLimiter;
import com.sewlect.feed.domain.FeedRefill;
import com.sewlect.feed.enums.RefillWait;
import com.sewlect.feed.properties.FeedProperties;
import com.sewlect.feed.properties.FeedRefillProperties;
import com.sewlect.feed.repository.FeedEntryRepository;
import com.sewlect.feed.support.FeedCursorCodec;
import com.sewlect.feed.support.InMemoryFeedRefillGuard;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.service.UserProfileQueryService;
import com.sewlect.identity.service.UserStylePreferenceQueryService;
import com.sewlect.outfit.engine.AssemblyStats;
import com.sewlect.outfit.entity.Outfit;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.task.AsyncTaskExecutor;

import java.math.BigDecimal;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.Future;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoMoreInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class FeedRefillStalenessTest {

    private static final int PAGE_SIZE = 20;
    private static final int MAX_RECOMPOSES = 2;

    @Mock
    private UserProfileQueryService userProfileQueryService;
    @Mock
    private UserStylePreferenceQueryService userStylePreferenceQueryService;
    @Mock
    private FeedRefillComposer composer;
    @Mock
    private PopularFeedService popularFeedService;
    @Mock
    private FeedEntryRepository feedEntryRepository;
    @Mock
    private FeedEntryPersistenceService feedEntryPersistenceService;
    @Mock
    private FeedRankingService feedRankingService;
    @Mock
    private FeedRefillAwaiter feedRefillAwaiter;
    @Mock
    private AsyncTaskExecutor executor;
    @Mock
    private RateLimiter rateLimiter;

    private InMemoryFeedRefillGuard guard;
    private FeedGenerationService service;
    private final UUID userId = UUID.randomUUID();
    private final UserProfile oldProfile = UserProfile.builder().userId(userId)
            .averageBudgetPerOutfit(new BigDecimal("300")).build();
    private final UserProfile newProfile = UserProfile.builder().userId(userId)
            .averageBudgetPerOutfit(new BigDecimal("80")).build();
    private final Outfit oldOutfit = Outfit.builder().id(UUID.randomUUID()).build();
    private final Outfit newOutfit = Outfit.builder().id(UUID.randomUUID()).build();

    @BeforeEach
    void setUp() {
        guard = new InMemoryFeedRefillGuard();
        service = new FeedGenerationService(userProfileQueryService, userStylePreferenceQueryService, composer,
                popularFeedService, feedEntryRepository, feedEntryPersistenceService, feedRankingService,
                new FeedCursorCodec(), guard, feedRefillAwaiter, executor,
                new FeedProperties(PAGE_SIZE, 30, 300000, 20, 60, Duration.ofHours(1), Duration.ofHours(1)), rateLimiter,
                new FeedResetService(feedEntryPersistenceService, new FeedProperties(PAGE_SIZE, 30, 300000, 20, 60, Duration.ofHours(1), Duration.ofHours(1)), rateLimiter),
                new FeedRefillProperties(MAX_RECOMPOSES));
    }

    @Test
    void aPreferenceChangeDuringARunningRefill_composesAgainAndQueuesTheNewResult() {
        when(userProfileQueryService.getById(userId)).thenReturn(oldProfile, newProfile);
        when(composer.compose(oldProfile)).thenAnswer(invocation -> {
            service.startBackgroundRefill(userId);
            return refill(oldOutfit);
        });
        when(composer.compose(newProfile)).thenReturn(refill(newOutfit));

        runBackgroundRefill();

        verify(feedEntryPersistenceService).enqueue(eq(userId), eq(List.of(newOutfit)), anyMap(), anyMap());
        verifyNoMoreInteractions(feedEntryPersistenceService);
        assertThat(guard.takeStale(userId)).isFalse();
        assertThat(guard.isClaimed(userId)).isFalse();
    }

    @Test
    void withNoChange_composesOnce() {
        when(userProfileQueryService.getById(userId)).thenReturn(oldProfile);
        when(composer.compose(oldProfile)).thenReturn(refill(oldOutfit));

        runBackgroundRefill();

        verify(composer).compose(oldProfile);
    }

    @Test
    void aMarkLeftFromAnEarlierRefill_causesNoRecompose() {
        guard.markStale(userId);
        when(userProfileQueryService.getById(userId)).thenReturn(oldProfile);
        when(composer.compose(oldProfile)).thenReturn(refill(oldOutfit));

        runBackgroundRefill();

        verify(composer).compose(oldProfile);
        assertThat(guard.takeStale(userId)).isFalse();
    }

    @Test
    void changesThatKeepComing_recomposeOnlyUpToTheCapThenQueueTheLastResult() {
        when(userProfileQueryService.getById(userId)).thenReturn(oldProfile);
        Outfit third = Outfit.builder().id(UUID.randomUUID()).build();
        List<FeedRefill> results = List.of(refill(oldOutfit), refill(newOutfit), refill(third));
        int[] composed = {0};
        when(composer.compose(oldProfile)).thenAnswer(invocation -> {
            guard.markStale(userId);
            return results.get(composed[0]++);
        });

        runBackgroundRefill();

        verify(composer, times(1 + MAX_RECOMPOSES)).compose(oldProfile);
        verify(feedEntryPersistenceService).enqueue(eq(userId), eq(List.of(third)), anyMap(), anyMap());
    }

    @Test
    void aPageTriggeredRefillWhileOneRuns_marksNothingStale() {
        guard.tryClaim(userId);
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(40L);
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(5L);

        service.getPage(userId, null, PAGE_SIZE);

        assertThat(guard.takeStale(userId)).isFalse();
    }

    @Test
    void aChangeDuringASynchronousTopUp_composesAgainTooAndReleasesTheClaim() {
        topUpNeeded(0L);
        when(feedRefillAwaiter.await(userId, null)).thenReturn(RefillWait.NO_REFILL);
        when(userProfileQueryService.getById(userId)).thenReturn(oldProfile, newProfile);
        when(composer.compose(oldProfile)).thenAnswer(invocation -> {
            assertThat(guard.isClaimed(userId)).isTrue();
            service.startBackgroundRefill(userId);
            return refill(oldOutfit);
        });
        when(composer.compose(newProfile)).thenReturn(refill(newOutfit));

        service.getPage(userId, null, PAGE_SIZE);

        verify(feedEntryPersistenceService).enqueue(eq(userId), eq(List.of(newOutfit)), anyMap(), anyMap());
        assertThat(guard.isClaimed(userId)).isFalse();
    }

    @Test
    void aSynchronousTopUpBesideARunningRefill_leavesTheMarkAndTheClaimToIt() {
        topUpNeeded(5L);
        guard.tryClaim(userId);
        guard.markStale(userId);
        when(userProfileQueryService.getById(userId)).thenReturn(oldProfile);
        when(composer.compose(oldProfile)).thenReturn(refill(oldOutfit));

        service.getPage(userId, null, PAGE_SIZE);

        verify(composer).compose(oldProfile);
        assertThat(guard.isClaimed(userId)).isTrue();
        assertThat(guard.takeStale(userId)).isTrue();
    }

    private void topUpNeeded(long waiting) {
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(waiting);
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(40L);
        when(rateLimiter.tryConsume(userId.toString(), new RateLimitPolicy("feed-top-up", 60, Duration.ofHours(1)))).thenReturn(true);
    }

    private void runBackgroundRefill() {
        ArgumentCaptor<Runnable> task = ArgumentCaptor.forClass(Runnable.class);
        when(executor.submit(task.capture())).thenReturn(mock(Future.class));
        service.startBackgroundRefill(userId);
        task.getValue().run();
    }

    private static FeedRefill refill(Outfit outfit) {
        return new FeedRefill(List.of(outfit), Map.of(), Map.of(), Map.of(), Map.of(), List.of(),
                new AssemblyStats(0, 0, 0, 0));
    }
}
