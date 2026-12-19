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
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.service.UserProfileQueryService;
import com.sewlect.identity.service.UserStylePreferenceQueryService;
import com.sewlect.outfit.domain.GeneratedOutfits;
import com.sewlect.outfit.engine.AssemblyStats;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.service.OutfitCandidateGenerator;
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
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor
@EnableConfigurationProperties(FeedProperties.class)
public class FeedGenerationService {

    static final String RESET_OPERATION_KEY = "feed-reset";
    private static final String TOP_UP_OPERATION_KEY = "feed-top-up";

    private final UserProfileQueryService userProfileQueryService;
    private final UserStylePreferenceQueryService userStylePreferenceQueryService;
    private final OutfitCandidateGenerator outfitCandidateGenerator;
    private final FeedEntryRepository feedEntryRepository;
    private final FeedEntryPersistenceService feedEntryPersistenceService;
    private final FeedRankingService feedRankingService;
    private final FeedCursorCodec feedCursorCodec;
    private final FeedRefillGuard feedRefillGuard;

    @Qualifier("feedRefillExecutor")
    private final AsyncTaskExecutor feedRefillExecutor;

    private final FeedProperties feedProperties;
    private final RateLimiter rateLimiter;

    public int refillFor(UUID userId) {
        UserProfile profile = userProfileQueryService.getById(userId);
        GeneratedOutfits generated = outfitCandidateGenerator.generate(profile);
        List<Outfit> candidates = generated.outfits();
        Set<UUID> preferredStyleTagIds = userStylePreferenceQueryService.findPreferredStyleTagIds(userId);
        List<Outfit> unqueued = excludeAlreadyQueued(userId, candidates);
        Map<UUID, BigDecimal> rankScores = feedRankingService.rankScores(profile, unqueued, preferredStyleTagIds);

        int saved = feedEntryPersistenceService.enqueue(userId, inRankOrder(unqueued, rankScores), rankScores);

        AssemblyStats stats = generated.stats();
        log.debug("Feed refill for user {}: {} candidates generated, {} new entries queued; {} attempts, {} failed "
                        + "the rules, {} failed the difference check, {} slot queries came back empty",
                userId, candidates.size(), saved, stats.attempts(), stats.ruleFailures(), stats.differenceFailures(),
                stats.emptySlotQueries());
        return saved;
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
        if (!rateLimiter.tryConsume(userId.toString(), TOP_UP_OPERATION_KEY,
                feedProperties.topUpRateLimitPerHour(), Duration.ofHours(1))) {
            log.warn("Synchronous feed top-up for user {} skipped: the hourly budget is spent; serving the {} waiting entries",
                    userId, waiting);
            return;
        }
        if (waiting == 0) {
            refillFor(userId);
            return;
        }
        try {
            refillFor(userId);
        } catch (RuntimeException e) {
            log.warn("Synchronous feed top-up failed for user {}; serving the {} waiting entries: {}",
                    userId, waiting, e.getMessage());
        }
    }

    private void triggerRefillIfNeeded(UUID userId) {
        long remaining = feedEntryRepository.countByUserIdAndShownAtIsNull(userId);
        if (remaining >= feedProperties.refillThreshold()) {
            return;
        }
        if (!feedRefillGuard.tryClaim(userId)) {
            return;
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
    }

    private List<Outfit> inRankOrder(List<Outfit> outfits, Map<UUID, BigDecimal> rankScores) {
        List<Outfit> ordered = new ArrayList<>(outfits);
        ordered.sort(Comparator.comparing((Outfit outfit) -> rankScores.get(outfit.getId()),
                Comparator.nullsLast(Comparator.reverseOrder())));
        return List.copyOf(ordered);
    }

    private List<Outfit> excludeAlreadyQueued(UUID userId, List<Outfit> candidates) {
        if (candidates.isEmpty()) {
            return List.of();
        }
        List<UUID> candidateIds = candidates.stream().map(Outfit::getId).toList();
        Set<UUID> queuedIds = new HashSet<>(feedEntryRepository.findOutfitIdsByUserIdAndOutfitIdIn(userId, candidateIds));

        Map<UUID, Outfit> unqueued = new LinkedHashMap<>();
        for (Outfit outfit : candidates) {
            if (!queuedIds.contains(outfit.getId())) {
                unqueued.putIfAbsent(outfit.getId(), outfit);
            }
        }
        return List.copyOf(unqueued.values());
    }
}
