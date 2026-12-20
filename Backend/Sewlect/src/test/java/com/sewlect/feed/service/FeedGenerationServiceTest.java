package com.sewlect.feed.service;

import com.sewlect.common.exception.RateLimitExceededException;
import com.sewlect.common.ratelimit.RateLimitPolicy;
import com.sewlect.common.ratelimit.RateLimiter;
import com.sewlect.feed.domain.PopularOutfits;
import com.sewlect.feed.dto.FeedCursor;
import com.sewlect.feed.dto.FeedPage;
import com.sewlect.feed.entity.FeedEntry;
import com.sewlect.feed.enums.FeedSource;
import com.sewlect.feed.enums.RefillWait;
import com.sewlect.feed.properties.FeedMixProperties;
import com.sewlect.feed.properties.FeedNewStylesProperties;
import com.sewlect.feed.properties.FeedProperties;
import com.sewlect.feed.properties.FeedRefillProperties;
import com.sewlect.feed.repository.FeedEntryRepository;
import com.sewlect.feed.support.FeedCursorCodec;
import com.sewlect.feed.support.FeedMix;
import com.sewlect.feed.support.FeedRefillGuard;
import com.sewlect.identity.entity.User;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.service.UserProfileQueryService;
import com.sewlect.identity.service.UserStylePreferenceQueryService;
import com.sewlect.outfit.domain.GeneratedOutfits;
import com.sewlect.outfit.engine.AssemblyStats;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.properties.OutfitGenerationProperties;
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
import java.util.Arrays;
import java.util.Base64;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.Future;
import java.util.stream.Collectors;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.ArgumentMatchers.argThat;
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
    @Mock
    private PopularFeedService popularFeedService;
    @Mock
    private FeedRefillAwaiter feedRefillAwaiter;

    private final FeedProperties feedProperties = new FeedProperties(PAGE_SIZE, 30, 300000, 20, TOP_UP_BUDGET, Duration.ofHours(1), Duration.ofHours(1));
    private final FeedCursorCodec feedCursorCodec = new FeedCursorCodec();

    private FeedGenerationService service;
    private UUID userId;
    private UserProfile profile;

    @BeforeEach
    void setUp() {
        FeedRefillComposer composer = new FeedRefillComposer(userStylePreferenceQueryService, outfitCandidateGenerator,
                popularFeedService, feedEntryRepository, feedRankingService, new FeedMix(new FeedMixProperties(1, 0, 0)),
                new FeedNewStylesProperties(2), new OutfitGenerationProperties(50, 500, new BigDecimal("0.10")),
                new Random(1));
        service = new FeedGenerationService(userProfileQueryService, userStylePreferenceQueryService, composer,
                popularFeedService, feedEntryRepository, feedEntryPersistenceService, feedRankingService,
                feedCursorCodec, feedRefillGuard, feedRefillAwaiter, feedRefillExecutor, feedProperties, rateLimiter,
                new FeedResetService(feedEntryPersistenceService, feedProperties, rateLimiter),
                new FeedRefillProperties(2));

        userId = UUID.randomUUID();
        User user = User.builder().id(userId).build();
        profile = UserProfile.builder().userId(userId).user(user).averageBudgetPerOutfit(new BigDecimal("100")).build();
        lenient().when(userProfileQueryService.getById(userId)).thenReturn(profile);
        lenient().when(popularFeedService.pick(eq(profile), anyInt())).thenReturn(PopularOutfits.NONE);
        lenient().when(feedRefillAwaiter.await(eq(userId), any())).thenReturn(RefillWait.NO_REFILL);
        lenient().when(rateLimiter.tryConsume(userId.toString(), new RateLimitPolicy("feed-top-up", TOP_UP_BUDGET, Duration.ofHours(1))))
                .thenReturn(true);
    }

    @Test
    void refillFor_queuesTheNewCandidatesHighestRankFirst() {
        Outfit low = outfitWithId();
        Outfit high = outfitWithId();
        Outfit middle = outfitWithId();
        when(outfitCandidateGenerator.generate(eq(profile), any())).thenReturn(generated(low, high, middle));
        when(feedEntryRepository.findOutfitIdsByUserIdAndOutfitIdIn(eq(userId), any())).thenReturn(List.of());
        Map<UUID, BigDecimal> scores = Map.of(low.getId(), new BigDecimal("0.3000"),
                high.getId(), new BigDecimal("0.9000"), middle.getId(), new BigDecimal("0.6000"));
        when(feedRankingService.rankScores(eq(profile), eq(List.of(low, high, middle)), any())).thenReturn(scores);
        when(feedEntryPersistenceService.enqueue(eq(userId), any(), eq(scores), any())).thenReturn(3);

        int queued = service.refillFor(userId);

        assertThat(queued).isEqualTo(3);
        verify(feedEntryPersistenceService).enqueue(userId, List.of(high, middle, low), scores,
                forYou(high, middle, low));
    }

    @Test
    void refillFor_equalScores_keepTheGeneratorsOrderAndAMissingScoreGoesLast() {
        Outfit first = outfitWithId();
        Outfit unscored = outfitWithId();
        Outfit second = outfitWithId();
        when(outfitCandidateGenerator.generate(eq(profile), any())).thenReturn(generated(unscored, first, second));
        when(feedEntryRepository.findOutfitIdsByUserIdAndOutfitIdIn(eq(userId), any())).thenReturn(List.of());
        Map<UUID, BigDecimal> scores = new HashMap<>();
        scores.put(first.getId(), new BigDecimal("0.5000"));
        scores.put(second.getId(), new BigDecimal("0.5000"));
        when(feedRankingService.rankScores(any(), any(), any())).thenReturn(scores);

        service.refillFor(userId);

        verify(feedEntryPersistenceService).enqueue(eq(userId), eq(List.of(first, second, unscored)), eq(scores), any());
    }

    @Test
    void refillFor_candidatesAlreadyQueuedOrShown_areLeftOut() {
        Outfit alreadyPresent = outfitWithId();
        Outfit brandNew = outfitWithId();
        when(outfitCandidateGenerator.generate(eq(profile), any())).thenReturn(generated(alreadyPresent, brandNew));
        when(feedEntryRepository.findOutfitIdsByUserIdAndOutfitIdIn(userId,
                List.of(alreadyPresent.getId(), brandNew.getId()))).thenReturn(List.of(alreadyPresent.getId()));
        Map<UUID, BigDecimal> scores = Map.of(brandNew.getId(), new BigDecimal("0.6000"));
        when(feedRankingService.rankScores(eq(profile), eq(List.of(brandNew)), any())).thenReturn(scores);

        service.refillFor(userId);

        verify(feedEntryPersistenceService).enqueue(userId, List.of(brandNew), scores, forYou(brandNew));
    }

    @Test
    void refillFor_theSameOutfitTwice_isRankedAndQueuedOnce() {
        Outfit reused = outfitWithId();
        when(outfitCandidateGenerator.generate(eq(profile), any())).thenReturn(generated(reused, reused));
        when(feedEntryRepository.findOutfitIdsByUserIdAndOutfitIdIn(eq(userId), any())).thenReturn(List.of());
        Map<UUID, BigDecimal> scores = Map.of(reused.getId(), new BigDecimal("0.4000"));
        when(feedRankingService.rankScores(eq(profile), eq(List.of(reused)), any())).thenReturn(scores);

        service.refillFor(userId);

        verify(feedEntryPersistenceService).enqueue(userId, List.of(reused), scores, forYou(reused));
    }

    @Test
    void refillFor_noCandidates_neverQueriesTheQueueAndQueuesNothing() {
        when(outfitCandidateGenerator.generate(eq(profile), any())).thenReturn(generated());

        assertThat(service.refillFor(userId)).isZero();

        verify(feedEntryRepository, never()).findOutfitIdsByUserIdAndOutfitIdIn(any(), any());
        verify(feedEntryPersistenceService).enqueue(userId, List.of(), Map.of(), Map.of());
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
        order.verify(feedEntryPersistenceService).enqueue(eq(userId), any(), anyMap(), anyMap());
        order.verify(feedEntryPersistenceService).takePage(userId, null, PAGE_SIZE);
        assertThat(page.nextCursor()).isNotNull();
    }

    @Test
    void getPage_nothingWaitingAndTheRefillFails_propagatesTheFailure() {
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(0L);
        when(outfitCandidateGenerator.generate(eq(profile), any())).thenThrow(new IllegalStateException("generator down"));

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

        verify(feedEntryPersistenceService).enqueue(eq(userId), any(), anyMap(), anyMap());
    }

    @Test
    void getPage_fewerThanAPageWaitingAndTheTopUpFails_servesWhatIsWaiting() {
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(5L);
        when(outfitCandidateGenerator.generate(eq(profile), any())).thenThrow(new IllegalStateException("generator down"));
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
        when(rateLimiter.tryConsume(userId.toString(), new RateLimitPolicy("feed-top-up", TOP_UP_BUDGET, Duration.ofHours(1))))
                .thenReturn(false);
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(5L);
        when(feedEntryPersistenceService.takePage(userId, null, PAGE_SIZE)).thenReturn(List.of(entryAt(1), entryAt(2)));
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(40L);

        FeedPage page = service.getPage(userId, null, PAGE_SIZE);

        assertThat(page.entries()).hasSize(2);
        verifyNoInteractions(outfitCandidateGenerator);
        verify(feedEntryPersistenceService, never()).enqueue(any(), any(), anyMap(), anyMap());
    }

    @Test
    void getPage_nothingWaitingAndTheTopUpBudgetIsSpent_isAnEmptyPageNotAGeneration() {
        when(rateLimiter.tryConsume(userId.toString(), new RateLimitPolicy("feed-top-up", TOP_UP_BUDGET, Duration.ofHours(1))))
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

        verify(rateLimiter, never()).tryConsume(any(), argThat((RateLimitPolicy policy) -> policy != null && policy.operationKey().equals("feed-top-up")));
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
        verify(outfitCandidateGenerator, times(1)).generate(eq(profile), any());
    }

    @SuppressWarnings("unchecked")
    @Test
    void backgroundRefillTask_refillThrows_isSwallowedAndTheLeaseIsReleased() {
        stubFullPage();
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(5L);
        when(feedRefillGuard.tryClaim(userId)).thenReturn(true);
        when(outfitCandidateGenerator.generate(eq(profile), any())).thenThrow(new IllegalStateException("generator down"));
        ArgumentCaptor<Runnable> task = ArgumentCaptor.forClass(Runnable.class);
        when(feedRefillExecutor.submit(task.capture())).thenReturn(mock(Future.class));

        service.getPage(userId, null, PAGE_SIZE);

        assertThatCode(() -> task.getValue().run()).doesNotThrowAnyException();
        verify(feedRefillGuard).release(userId);
    }

    @Test
    void getPage_aRunningRefillLands_servesItWithoutASynchronousGeneration() {
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(0L);
        when(feedRefillAwaiter.await(userId, null)).thenReturn(RefillWait.ENTRIES_WAITING);
        when(feedEntryPersistenceService.takePage(userId, null, PAGE_SIZE)).thenReturn(List.of(entryAt(1)));
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(40L);

        FeedPage page = service.getPage(userId, null, PAGE_SIZE);

        assertThat(page.entries()).hasSize(1);
        verifyNoInteractions(outfitCandidateGenerator);
        verify(rateLimiter, never()).tryConsume(any(), argThat((RateLimitPolicy policy) -> policy != null && policy.operationKey().equals("feed-top-up")));
    }

    @Test
    void getPage_stillEmptyAfterTheWait_queuesAPageOfPopularOutfitsInstead() {
        Outfit popular = outfitWithId();
        Map<UUID, BigDecimal> scores = Map.of(popular.getId(), new BigDecimal("0.7000"));
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(0L);
        when(feedRefillAwaiter.await(userId, null)).thenReturn(RefillWait.STILL_EMPTY);
        when(popularFeedService.pick(profile, PAGE_SIZE))
                .thenReturn(new PopularOutfits(List.of(popular), List.of(Set.of())));
        when(feedRankingService.rankScores(eq(profile), eq(List.of(popular)), any())).thenReturn(scores);
        when(feedEntryPersistenceService.enqueue(userId, List.of(popular), scores,
                Map.of(popular.getId(), FeedSource.LIKED_BY_OTHERS))).thenReturn(1);
        when(feedEntryPersistenceService.takePage(userId, null, PAGE_SIZE)).thenReturn(List.of(entryAt(1)));
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(40L);

        FeedPage page = service.getPage(userId, null, PAGE_SIZE);

        assertThat(page.entries()).hasSize(1);
        verifyNoInteractions(outfitCandidateGenerator);
    }

    @Test
    void getPage_stillEmptyAfterTheWaitAndNothingPopular_topsUpSynchronously() {
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(0L);
        when(feedRefillAwaiter.await(userId, null)).thenReturn(RefillWait.STILL_EMPTY);
        stubRefill();
        when(feedEntryPersistenceService.takePage(userId, null, PAGE_SIZE)).thenReturn(List.of(entryAt(1)));
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(40L);

        service.getPage(userId, null, PAGE_SIZE);

        verify(outfitCandidateGenerator).generate(eq(profile), any());
    }

    @Test
    void getPage_someEntriesWaiting_neverWaitsForARunningRefill() {
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(5L);
        stubRefill();
        when(feedEntryPersistenceService.takePage(userId, null, PAGE_SIZE)).thenReturn(List.of(entryAt(1)));
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(40L);

        service.getPage(userId, null, PAGE_SIZE);

        verifyNoInteractions(feedRefillAwaiter);
    }

    @Test
    void startBackgroundRefill_claimsAndSubmitsWhateverIsWaiting() {
        when(feedRefillGuard.tryClaim(userId)).thenReturn(true);

        service.startBackgroundRefill(userId);

        verify(feedRefillExecutor).submit(any(Runnable.class));
        verifyNoInteractions(feedEntryRepository);
    }

    @Test
    void reset_underTheLimit_consumesTheFeedResetKeyThenDeletesTheUnseenEntries() {
        when(rateLimiter.tryConsume(userId.toString(), new RateLimitPolicy("feed-reset", 20, Duration.ofHours(1)))).thenReturn(true);

        service.reset(userId);

        InOrder order = inOrder(rateLimiter, feedEntryPersistenceService);
        order.verify(rateLimiter).tryConsume(userId.toString(), new RateLimitPolicy("feed-reset", 20, Duration.ofHours(1)));
        order.verify(feedEntryPersistenceService).deleteUnseen(userId);
    }

    @Test
    void reset_limitExhausted_throwsRateLimitExceededAndDeletesNothing() {
        when(rateLimiter.tryConsume(userId.toString(), new RateLimitPolicy("feed-reset", 20, Duration.ofHours(1)))).thenReturn(false);

        assertThatThrownBy(() -> service.reset(userId)).isInstanceOf(RateLimitExceededException.class);

        verify(feedEntryPersistenceService, never()).deleteUnseen(any());
    }

    @Test
    void reset_neverRegeneratesTheFeedItself() {
        when(rateLimiter.tryConsume(anyString(), any(RateLimitPolicy.class))).thenReturn(true);

        service.reset(userId);

        verifyNoInteractions(outfitCandidateGenerator, feedRefillExecutor, feedRefillGuard);
    }

    private static Map<UUID, FeedSource> forYou(Outfit... outfits) {
        return Arrays.stream(outfits).collect(Collectors.toMap(Outfit::getId, outfit -> FeedSource.FOR_YOU));
    }

    private void stubRefill() {
        Outfit outfit = outfitWithId();
        when(outfitCandidateGenerator.generate(eq(profile), any())).thenReturn(generated(outfit));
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
        return new GeneratedOutfits(List.of(outfits), Arrays.stream(outfits).<Set<UUID>>map(outfit -> Set.of()).toList(),
                new AssemblyStats(outfits.length, 0, 0, 0));
    }
}
