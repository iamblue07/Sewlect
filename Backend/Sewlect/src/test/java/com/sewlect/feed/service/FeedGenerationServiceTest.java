package com.sewlect.feed.service;

import com.sewlect.common.exception.RateLimitExceededException;
import com.sewlect.common.ratelimit.RateLimiter;
import com.sewlect.feed.dto.FeedCursor;
import com.sewlect.feed.dto.FeedPage;
import com.sewlect.feed.entity.FeedEntry;
import com.sewlect.feed.properties.FeedProperties;
import com.sewlect.feed.repository.FeedEntryRepository;
import com.sewlect.feed.support.FeedCursorCodec;
import com.sewlect.feed.support.FeedRefillGuard;
import com.sewlect.identity.entity.User;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.service.UserProfileQueryService;
import com.sewlect.identity.service.UserStylePreferenceQueryService;
import com.sewlect.outfit.domain.GeneratedOutfits;
import com.sewlect.outfit.engine.AssemblyStats;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.service.OutfitCandidateGenerator;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InOrder;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.task.AsyncTaskExecutor;
import org.springframework.core.task.TaskRejectedException;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Base64;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.Future;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.inOrder;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class FeedGenerationServiceTest {

    private static final int PAGE_SIZE = 20;
    private static final int TOP_UP_BUDGET = 60;

    @Mock
    private UserProfileQueryService userProfileQueryService;
    @Mock
    private UserStylePreferenceQueryService userStylePreferenceQueryService;
    @Mock
    private OutfitCandidateGenerator outfitCandidateGenerator;
    @Mock
    private FeedEntryRepository feedEntryRepository;
    @Mock
    private FeedEntryPersistenceService feedEntryPersistenceService;
    @Mock
    private FeedRankingService feedRankingService;
    @Mock
    private FeedRefillGuard feedRefillGuard;
    @Mock
    private AsyncTaskExecutor feedRefillExecutor;
    @Mock
    private RateLimiter rateLimiter;

    private final FeedProperties feedProperties = new FeedProperties(PAGE_SIZE, 30, 300000, 20, TOP_UP_BUDGET);
    private final FeedCursorCodec feedCursorCodec = new FeedCursorCodec();

    private FeedGenerationService service;
    private UUID userId;
    private UserProfile profile;

    @BeforeEach
    void setUp() {
        service = new FeedGenerationService(userProfileQueryService, userStylePreferenceQueryService,
                outfitCandidateGenerator, feedEntryRepository, feedEntryPersistenceService, feedRankingService,
                feedCursorCodec, feedRefillGuard, feedRefillExecutor, feedProperties, rateLimiter);

        userId = UUID.randomUUID();
        User user = User.builder().id(userId).build();
        profile = UserProfile.builder().userId(userId).user(user).averageBudgetPerOutfit(new BigDecimal("100")).build();
        lenient().when(userProfileQueryService.getById(userId)).thenReturn(profile);
        lenient().when(rateLimiter.tryConsume(userId.toString(), "feed-top-up", TOP_UP_BUDGET, Duration.ofHours(1)))
                .thenReturn(true);
    }

    @Test
    void refillFor_queuesTheNewCandidatesHighestRankFirst() {
        Outfit low = outfitWithId();
        Outfit high = outfitWithId();
        Outfit middle = outfitWithId();
        when(outfitCandidateGenerator.generate(profile)).thenReturn(generated(low, high, middle));
        when(feedEntryRepository.findOutfitIdsByUserIdAndOutfitIdIn(eq(userId), any())).thenReturn(List.of());
        Map<UUID, BigDecimal> scores = Map.of(low.getId(), new BigDecimal("0.3000"),
                high.getId(), new BigDecimal("0.9000"), middle.getId(), new BigDecimal("0.6000"));
        when(feedRankingService.rankScores(eq(profile), eq(List.of(low, high, middle)), any())).thenReturn(scores);
        when(feedEntryPersistenceService.enqueue(eq(userId), any(), eq(scores))).thenReturn(3);

        int queued = service.refillFor(userId);

        assertThat(queued).isEqualTo(3);
        verify(feedEntryPersistenceService).enqueue(userId, List.of(high, middle, low), scores);
    }

    @Test
    void refillFor_equalScores_keepTheGeneratorsOrderAndAMissingScoreGoesLast() {
        Outfit first = outfitWithId();
        Outfit unscored = outfitWithId();
        Outfit second = outfitWithId();
        when(outfitCandidateGenerator.generate(profile)).thenReturn(generated(unscored, first, second));
        when(feedEntryRepository.findOutfitIdsByUserIdAndOutfitIdIn(eq(userId), any())).thenReturn(List.of());
        Map<UUID, BigDecimal> scores = new HashMap<>();
        scores.put(first.getId(), new BigDecimal("0.5000"));
        scores.put(second.getId(), new BigDecimal("0.5000"));
        when(feedRankingService.rankScores(any(), any(), any())).thenReturn(scores);

        service.refillFor(userId);

        verify(feedEntryPersistenceService).enqueue(userId, List.of(first, second, unscored), scores);
    }

    @Test
    void refillFor_candidatesAlreadyQueuedOrShown_areLeftOut() {
        Outfit alreadyPresent = outfitWithId();
        Outfit brandNew = outfitWithId();
        when(outfitCandidateGenerator.generate(profile)).thenReturn(generated(alreadyPresent, brandNew));
        when(feedEntryRepository.findOutfitIdsByUserIdAndOutfitIdIn(userId,
                List.of(alreadyPresent.getId(), brandNew.getId()))).thenReturn(List.of(alreadyPresent.getId()));
        Map<UUID, BigDecimal> scores = Map.of(brandNew.getId(), new BigDecimal("0.6000"));
        when(feedRankingService.rankScores(eq(profile), eq(List.of(brandNew)), any())).thenReturn(scores);

        service.refillFor(userId);

        verify(feedEntryPersistenceService).enqueue(userId, List.of(brandNew), scores);
    }

    @Test
    void refillFor_theSameOutfitTwice_isRankedAndQueuedOnce() {
        Outfit reused = outfitWithId();
        when(outfitCandidateGenerator.generate(profile)).thenReturn(generated(reused, reused));
        when(feedEntryRepository.findOutfitIdsByUserIdAndOutfitIdIn(eq(userId), any())).thenReturn(List.of());
        Map<UUID, BigDecimal> scores = Map.of(reused.getId(), new BigDecimal("0.4000"));
        when(feedRankingService.rankScores(eq(profile), eq(List.of(reused)), any())).thenReturn(scores);

        service.refillFor(userId);

        verify(feedEntryPersistenceService).enqueue(userId, List.of(reused), scores);
    }

    @Test
    void refillFor_noCandidates_neverQueriesTheQueueAndQueuesNothing() {
        when(outfitCandidateGenerator.generate(profile)).thenReturn(generated());
        when(feedRankingService.rankScores(any(), any(), any())).thenReturn(Map.of());

        assertThat(service.refillFor(userId)).isZero();

        verify(feedEntryRepository, never()).findOutfitIdsByUserIdAndOutfitIdIn(any(), any());
        verify(feedEntryPersistenceService).enqueue(userId, List.of(), Map.of());
    }

    @Test
    void getPage_enoughWaiting_takesThePageWithoutATopUpAndEncodesTheLastPosition() {
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(40L);
        when(feedEntryPersistenceService.takePage(userId, null, PAGE_SIZE))
                .thenReturn(List.of(entryAt(7), entryAt(9)));
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(38L);

        FeedPage page = service.getPage(userId, null, PAGE_SIZE);

        assertThat(page.entries()).hasSize(2);
        assertThat(feedCursorCodec.decode(page.nextCursor())).contains(new FeedCursor(9));
        verifyNoInteractions(outfitCandidateGenerator, feedRefillExecutor);
    }

    @Test
    void getPage_aCursor_countsAndReadsAfterItsPosition() {
        FeedCursor cursor = new FeedCursor(41);
        String token = feedCursorCodec.encode(cursor);
        when(feedEntryPersistenceService.countWaiting(userId, cursor)).thenReturn(40L);
        when(feedEntryPersistenceService.takePage(userId, cursor, PAGE_SIZE)).thenReturn(List.of(entryAt(42)));
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(40L);

        FeedPage page = service.getPage(userId, token, PAGE_SIZE);

        assertThat(feedCursorCodec.decode(page.nextCursor())).contains(new FeedCursor(42));
    }

    @Test
    void getPage_anOldRankCursor_isServedAsTheFirstPage() {
        String oldCursor = Base64.getUrlEncoder().withoutPadding()
                .encodeToString(("0.7500:" + UUID.randomUUID()).getBytes(StandardCharsets.UTF_8));
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(40L);
        when(feedEntryPersistenceService.takePage(userId, null, PAGE_SIZE)).thenReturn(List.of(entryAt(1)));
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(40L);

        FeedPage page = service.getPage(userId, oldCursor, PAGE_SIZE);

        assertThat(page.entries()).hasSize(1);
        verify(feedEntryPersistenceService).takePage(userId, null, PAGE_SIZE);
    }

    @Test
    void getPage_nothingWaiting_refillsSynchronouslyBeforeTakingThePage() {
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(0L);
        stubRefill();
        when(feedEntryPersistenceService.takePage(userId, null, PAGE_SIZE)).thenReturn(List.of(entryAt(3)));
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(40L);

        FeedPage page = service.getPage(userId, null, PAGE_SIZE);

        InOrder order = inOrder(feedEntryPersistenceService);
        order.verify(feedEntryPersistenceService).enqueue(eq(userId), any(), anyMap());
        order.verify(feedEntryPersistenceService).takePage(userId, null, PAGE_SIZE);
        assertThat(page.nextCursor()).isNotNull();
    }

    @Test
    void getPage_nothingWaitingAndTheRefillFails_propagatesTheFailure() {
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(0L);
        when(outfitCandidateGenerator.generate(profile)).thenThrow(new IllegalStateException("generator down"));

        assertThatThrownBy(() -> service.getPage(userId, null, PAGE_SIZE)).isInstanceOf(IllegalStateException.class);

        verify(feedEntryPersistenceService, never()).takePage(any(), any(), anyInt());
    }

    @Test
    void getPage_fewerThanAPageWaiting_topsUpSynchronously() {
        FeedCursor cursor = new FeedCursor(60);
        when(feedEntryPersistenceService.countWaiting(userId, cursor)).thenReturn(5L);
        stubRefill();
        when(feedEntryPersistenceService.takePage(userId, cursor, PAGE_SIZE)).thenReturn(List.of(entryAt(61)));
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(40L);

        service.getPage(userId, feedCursorCodec.encode(cursor), PAGE_SIZE);

        verify(feedEntryPersistenceService).enqueue(eq(userId), any(), anyMap());
    }

    @Test
    void getPage_fewerThanAPageWaitingAndTheTopUpFails_servesWhatIsWaiting() {
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(5L);
        when(outfitCandidateGenerator.generate(profile)).thenThrow(new IllegalStateException("generator down"));
        when(feedEntryPersistenceService.takePage(userId, null, PAGE_SIZE))
                .thenReturn(List.of(entryAt(1), entryAt(2), entryAt(3), entryAt(4), entryAt(5)));
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(40L);

        FeedPage page = service.getPage(userId, null, PAGE_SIZE);

        assertThat(page.entries()).hasSize(5);
        assertThat(feedCursorCodec.decode(page.nextCursor())).contains(new FeedCursor(5));
    }

    @Test
    void getPage_aShortButNonEmptyPage_stillCarriesANextCursor() {
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(1L);
        stubRefill();
        when(feedEntryPersistenceService.takePage(userId, null, PAGE_SIZE)).thenReturn(List.of(entryAt(12)));
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(40L);

        FeedPage page = service.getPage(userId, null, PAGE_SIZE);

        assertThat(feedCursorCodec.decode(page.nextCursor())).contains(new FeedCursor(12));
    }

    @Test
    void getPage_emptyAfterTheTopUp_isTheEndWithANullCursor() {
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(0L);
        stubRefill();
        when(feedEntryPersistenceService.takePage(userId, null, PAGE_SIZE)).thenReturn(List.of());
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(40L);

        FeedPage page = service.getPage(userId, null, PAGE_SIZE);

        assertThat(page.entries()).isEmpty();
        assertThat(page.nextCursor()).isNull();
    }

    @Test
    void getPage_theTopUpBudgetIsSpent_servesWhatIsWaitingWithoutGenerating() {
        when(rateLimiter.tryConsume(userId.toString(), "feed-top-up", TOP_UP_BUDGET, Duration.ofHours(1)))
                .thenReturn(false);
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(5L);
        when(feedEntryPersistenceService.takePage(userId, null, PAGE_SIZE)).thenReturn(List.of(entryAt(1), entryAt(2)));
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(40L);

        FeedPage page = service.getPage(userId, null, PAGE_SIZE);

        assertThat(page.entries()).hasSize(2);
        verifyNoInteractions(outfitCandidateGenerator);
        verify(feedEntryPersistenceService, never()).enqueue(any(), any(), anyMap());
    }

    @Test
    void getPage_nothingWaitingAndTheTopUpBudgetIsSpent_isAnEmptyPageNotAGeneration() {
        when(rateLimiter.tryConsume(userId.toString(), "feed-top-up", TOP_UP_BUDGET, Duration.ofHours(1)))
                .thenReturn(false);
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(0L);
        when(feedEntryPersistenceService.takePage(userId, null, PAGE_SIZE)).thenReturn(List.of());
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(0L);
        when(feedRefillGuard.tryClaim(userId)).thenReturn(false);

        FeedPage page = service.getPage(userId, null, PAGE_SIZE);

        assertThat(page.entries()).isEmpty();
        assertThat(page.nextCursor()).isNull();
        verifyNoInteractions(outfitCandidateGenerator);
    }

    @Test
    void getPage_enoughWaiting_spendsNoTopUpBudget() {
        stubFullPage();
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(40L);

        service.getPage(userId, null, PAGE_SIZE);

        verify(rateLimiter, never()).tryConsume(any(), eq("feed-top-up"), anyInt(), any());
    }

    @Test
    void getPage_belowTheRefillThreshold_submitsABackgroundRefill() {
        stubFullPage();
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(10L);
        when(feedRefillGuard.tryClaim(userId)).thenReturn(true);

        service.getPage(userId, null, PAGE_SIZE);

        verify(feedRefillExecutor).submit(any(Runnable.class));
    }

    @Test
    void getPage_atOrAboveTheRefillThreshold_neverClaimsOrSubmits() {
        stubFullPage();
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(30L);

        service.getPage(userId, null, PAGE_SIZE);

        verify(feedRefillGuard, never()).tryClaim(any());
        verify(feedRefillExecutor, never()).submit(any(Runnable.class));
    }

    @Test
    void getPage_aRefillAlreadyInFlight_doesNotSubmitASecondOne() {
        stubFullPage();
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(5L);
        when(feedRefillGuard.tryClaim(userId)).thenReturn(false);

        service.getPage(userId, null, PAGE_SIZE);

        verify(feedRefillExecutor, never()).submit(any(Runnable.class));
    }

    @Test
    void getPage_aRejectedBackgroundRefill_releasesTheLeaseAndStillServesThePage() {
        stubFullPage();
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(5L);
        when(feedRefillGuard.tryClaim(userId)).thenReturn(true);
        when(feedRefillExecutor.submit(any(Runnable.class))).thenThrow(new TaskRejectedException("full"));

        FeedPage page = service.getPage(userId, null, PAGE_SIZE);

        assertThat(page.entries()).isNotEmpty();
        verify(feedRefillGuard).release(userId);
    }

    @SuppressWarnings("unchecked")
    @Test
    void backgroundRefillTask_onSuccess_releasesTheLease() {
        stubFullPage();
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(5L);
        when(feedRefillGuard.tryClaim(userId)).thenReturn(true);
        stubRefill();
        ArgumentCaptor<Runnable> task = ArgumentCaptor.forClass(Runnable.class);
        when(feedRefillExecutor.submit(task.capture())).thenReturn(mock(Future.class));

        service.getPage(userId, null, PAGE_SIZE);
        task.getValue().run();

        verify(feedRefillGuard).release(userId);
        verify(outfitCandidateGenerator, times(1)).generate(profile);
    }

    @SuppressWarnings("unchecked")
    @Test
    void backgroundRefillTask_refillThrows_isSwallowedAndTheLeaseIsReleased() {
        stubFullPage();
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(5L);
        when(feedRefillGuard.tryClaim(userId)).thenReturn(true);
        when(outfitCandidateGenerator.generate(profile)).thenThrow(new IllegalStateException("generator down"));
        ArgumentCaptor<Runnable> task = ArgumentCaptor.forClass(Runnable.class);
        when(feedRefillExecutor.submit(task.capture())).thenReturn(mock(Future.class));

        service.getPage(userId, null, PAGE_SIZE);

        assertThatCode(() -> task.getValue().run()).doesNotThrowAnyException();
        verify(feedRefillGuard).release(userId);
    }

    @Test
    void reset_underTheLimit_consumesTheFeedResetKeyThenDeletesTheUnseenEntries() {
        when(rateLimiter.tryConsume(userId.toString(), "feed-reset", 20, Duration.ofHours(1))).thenReturn(true);

        service.reset(userId);

        InOrder order = inOrder(rateLimiter, feedEntryPersistenceService);
        order.verify(rateLimiter).tryConsume(userId.toString(), "feed-reset", 20, Duration.ofHours(1));
        order.verify(feedEntryPersistenceService).deleteUnseen(userId);
    }

    @Test
    void reset_limitExhausted_throwsRateLimitExceededAndDeletesNothing() {
        when(rateLimiter.tryConsume(userId.toString(), "feed-reset", 20, Duration.ofHours(1))).thenReturn(false);

        assertThatThrownBy(() -> service.reset(userId)).isInstanceOf(RateLimitExceededException.class);

        verify(feedEntryPersistenceService, never()).deleteUnseen(any());
    }

    @Test
    void reset_neverRegeneratesTheFeedItself() {
        when(rateLimiter.tryConsume(any(), any(), anyInt(), any())).thenReturn(true);

        service.reset(userId);

        verifyNoInteractions(outfitCandidateGenerator, feedRefillExecutor, feedRefillGuard);
    }

    private void stubRefill() {
        Outfit outfit = outfitWithId();
        when(outfitCandidateGenerator.generate(profile)).thenReturn(generated(outfit));
        when(feedEntryRepository.findOutfitIdsByUserIdAndOutfitIdIn(eq(userId), any())).thenReturn(List.of());
        when(feedRankingService.rankScores(any(), any(), any()))
                .thenReturn(Map.of(outfit.getId(), new BigDecimal("0.5000")));
    }

    private void stubFullPage() {
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(40L);
        when(feedEntryPersistenceService.takePage(userId, null, PAGE_SIZE)).thenReturn(List.of(entryAt(1)));
    }

    private Outfit outfitWithId() {
        return Outfit.builder().id(UUID.randomUUID()).compatibilityScore(new BigDecimal("0.7")).build();
    }

    private FeedEntry entryAt(long position) {
        return FeedEntry.builder().id(UUID.randomUUID()).rankScore(new BigDecimal("0.6500")).position(position).build();
    }

    private static GeneratedOutfits generated(Outfit... outfits) {
        return new GeneratedOutfits(List.of(outfits), new AssemblyStats(outfits.length, 0, 0, 0));
    }
}
