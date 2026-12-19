package com.sewlect.feed.service;

import com.sewlect.common.exception.RateLimitExceededException;
import com.sewlect.common.ratelimit.RateLimiter;
import com.sewlect.feed.domain.FeedRefill;
import com.sewlect.feed.domain.PopularOutfits;
import com.sewlect.feed.dto.FeedCursor;
import com.sewlect.feed.dto.FeedPage;
import com.sewlect.feed.entity.FeedEntry;
import com.sewlect.feed.enums.FeedSource;
import com.sewlect.feed.enums.RefillWait;
import com.sewlect.feed.properties.FeedProperties;
import com.sewlect.feed.properties.FeedRefillProperties;
import com.sewlect.feed.repository.FeedEntryRepository;
import com.sewlect.feed.support.FeedCursorCodec;
import com.sewlect.feed.support.FeedRefillGuard;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.service.UserProfileQueryService;
import com.sewlect.identity.service.UserStylePreferenceQueryService;
import com.sewlect.outfit.engine.AssemblyStats;
import com.sewlect.outfit.entity.Outfit;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.core.task.AsyncTaskExecutor;
import org.springframework.core.task.TaskRejectedException;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

@Slf4j
@Service
@AllArgsConstructor
@EnableConfigurationProperties({FeedProperties.class, FeedRefillProperties.class})
public class FeedGenerationService {

    static final String RESET_OPERATION_KEY = "feed-reset";
    private static final String TOP_UP_OPERATION_KEY = "feed-top-up";

    private final UserProfileQueryService userProfileQueryService;
    private final UserStylePreferenceQueryService userStylePreferenceQueryService;
    private final FeedRefillComposer feedRefillComposer;
    private final PopularFeedService popularFeedService;
    private final FeedEntryRepository feedEntryRepository;
    private final FeedEntryPersistenceService feedEntryPersistenceService;
    private final FeedRankingService feedRankingService;
    private final FeedCursorCodec feedCursorCodec;
    private final FeedRefillGuard feedRefillGuard;
    private final FeedRefillAwaiter feedRefillAwaiter;

    @Qualifier("feedRefillExecutor")
    private final AsyncTaskExecutor feedRefillExecutor;

    private final FeedProperties feedProperties;
    private final RateLimiter rateLimiter;
    private final FeedRefillProperties refillProperties;

    public int refillFor(UUID userId) {
        return refill(userId, true);
    }

    private int refill(UUID userId, boolean holdsClaim) {
        FeedRefill refill = holdsClaim ? composeForCurrentPreferences(userId) : compose(userId);

        int saved = feedEntryPersistenceService.enqueue(userId, refill.outfits(), refill.rankScores(),
                refill.sources());

        AssemblyStats stats = refill.stats();
        log.debug("Feed refill for user {}: targets {}, built {}, moved to FOR_YOU {}; {} new entries queued; "
                        + "{} attempts, {} failed the rules, {} failed the difference check, {} slot queries came back "
                        + "empty", userId, refill.targets(), refill.built(), refill.movedToForYou(), saved,
                stats.attempts(), stats.ruleFailures(), stats.differenceFailures(), stats.emptySlotQueries());
        return saved;
    }

    public void startBackgroundRefill(UUID userId) {
        if (!submitRefillIfUnclaimed(userId)) {
            feedRefillGuard.markStale(userId);
        }
    }

    private FeedRefill composeForCurrentPreferences(UUID userId) {
        feedRefillGuard.takeStale(userId);
        FeedRefill refill = compose(userId);
        for (int recompose = 1; recompose <= refillProperties.maxRecomposes() && feedRefillGuard.takeStale(userId);
             recompose++) {
            log.debug("Feed preferences of user {} changed while their refill was composing; composing again "
                    + "({} of {})", userId, recompose, refillProperties.maxRecomposes());
            refill = compose(userId);
        }
        return refill;
    }

    private FeedRefill compose(UUID userId) {
        return feedRefillComposer.compose(userProfileQueryService.getById(userId));
    }

    private void refillNow(UUID userId) {
        boolean claimed = feedRefillGuard.tryClaim(userId);
        try {
            refill(userId, claimed);
        } finally {
            if (claimed) {
                feedRefillGuard.release(userId);
            }
        }
    }

    private boolean submitRefillIfUnclaimed(UUID userId) {
        if (!feedRefillGuard.tryClaim(userId)) {
            return false;
        }
        try {
            feedRefillExecutor.submit(() -> {
                try {
                    refillFor(userId);
                } catch (RuntimeException e) {
                    log.error("Background feed refill failed for user {}", userId, e);
                } finally {
                    feedRefillGuard.release(userId);
                }
            });
        } catch (TaskRejectedException e) {
            feedRefillGuard.release(userId);
            log.warn("Background feed refill for user {} was rejected by a full executor; the next page retries it",
                    userId);
        }
        return true;
    }

    public void reset(UUID userId) {
        if (!rateLimiter.tryConsume(userId.toString(), RESET_OPERATION_KEY,
                feedProperties.resetRateLimitPerHour(), Duration.ofHours(1))) {
            throw new RateLimitExceededException("Feed reset limit exceeded - try again later");
        }
        int deleted = feedEntryPersistenceService.deleteUnseen(userId);
        log.debug("Feed reset for user {}: {} unseen entries deleted", userId, deleted);
    }

    public FeedPage getPage(UUID userId, @Nullable String cursor, int pageSize) {
        FeedCursor after = feedCursorCodec.decode(cursor).orElse(null);
        if (cursor != null && after == null) {
            log.debug("Feed request for user {} carried an unreadable cursor; serving the first page", userId);
        }

        topUpIfShort(userId, after, pageSize);
        List<FeedEntry> page = feedEntryPersistenceService.takePage(userId, after, pageSize);
        triggerRefillIfNeeded(userId);

        String nextCursor = page.isEmpty()
                ? null
                : feedCursorCodec.encode(new FeedCursor(page.getLast().getPosition()));
        return new FeedPage(page, nextCursor);
    }

    private void topUpIfShort(UUID userId, @Nullable FeedCursor after, int pageSize) {
        long waiting = feedEntryPersistenceService.countWaiting(userId, after);
        if (waiting >= pageSize) {
            return;
        }
        if (waiting == 0 && servedByRunningRefill(userId, after, pageSize)) {
            return;
        }
        if (!rateLimiter.tryConsume(userId.toString(), TOP_UP_OPERATION_KEY,
                feedProperties.topUpRateLimitPerHour(), Duration.ofHours(1))) {
            log.warn("Synchronous feed top-up for user {} skipped: the hourly budget is spent; serving the {} waiting entries",
                    userId, waiting);
            return;
        }
        if (waiting == 0) {
            refillNow(userId);
            return;
        }
        try {
            refillNow(userId);
        } catch (RuntimeException e) {
            log.warn("Synchronous feed top-up failed for user {}; serving the {} waiting entries: {}",
                    userId, waiting, e.getMessage());
        }
    }

    private boolean servedByRunningRefill(UUID userId, @Nullable FeedCursor after, int pageSize) {
        RefillWait wait = feedRefillAwaiter.await(userId, after);
        return switch (wait) {
            case NO_REFILL -> false;
            case ENTRIES_WAITING -> true;
            case STILL_EMPTY -> enqueuePopular(userId, pageSize) > 0;
        };
    }

    private int enqueuePopular(UUID userId, int count) {
        UserProfile profile = userProfileQueryService.getById(userId);
        PopularOutfits popular = popularFeedService.pick(profile, count);
        if (popular.outfits().isEmpty()) {
            return 0;
        }
        Map<UUID, BigDecimal> rankScores = feedRankingService.rankScores(profile, popular.outfits(),
                userStylePreferenceQueryService.findPreferredStyleTagIds(userId));
        Map<UUID, FeedSource> sources = popular.outfits().stream()
                .map(Outfit::getId)
                .collect(Collectors.toMap(Function.identity(), outfitId -> FeedSource.LIKED_BY_OTHERS));
        return feedEntryPersistenceService.enqueue(userId, popular.outfits(), rankScores, sources);
    }

    private void triggerRefillIfNeeded(UUID userId) {
        long remaining = feedEntryRepository.countByUserIdAndShownAtIsNull(userId);
        if (remaining < feedProperties.refillThreshold()) {
            submitRefillIfUnclaimed(userId);
        }
    }
}
