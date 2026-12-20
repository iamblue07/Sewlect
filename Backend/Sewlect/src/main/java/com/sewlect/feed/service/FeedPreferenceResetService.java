package com.sewlect.feed.service;

import com.sewlect.identity.enums.FeedPreferenceChange;
import com.sewlect.identity.service.FeedPreferenceListener;
import com.sewlect.identity.service.UserProfileQueryService;
import com.sewlect.identity.service.UserStylePreferenceQueryService;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.util.OptionalInt;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor

public class FeedPreferenceResetService implements FeedPreferenceListener {

    private final FeedResetService feedResetService;
    private final FeedGenerationService feedGenerationService;
    private final UserProfileQueryService userProfileQueryService;
    private final UserStylePreferenceQueryService userStylePreferenceQueryService;


    @Override
    public boolean feedPreferencesChanged(UUID userId, FeedPreferenceChange change) {
        boolean needsOnboarding = change == FeedPreferenceChange.BUDGET
                || change == FeedPreferenceChange.FIRST_STYLES;
        if (needsOnboarding && !onboardingComplete(userId)) {
            return false;
        }
        boolean cleared = change != FeedPreferenceChange.FIRST_STYLES && clearUnseen(userId, change);
        startRefillAfterCommit(userId);
        return cleared;
    }

    private boolean onboardingComplete(UUID userId) {
        return userProfileQueryService.getById(userId).getSex() != null
                && !userStylePreferenceQueryService.findPreferredStyleTagIds(userId).isEmpty();
    }

    private boolean clearUnseen(UUID userId, FeedPreferenceChange change) {
        OptionalInt deleted = feedResetService.tryClearUnseen(userId);
        if (deleted.isEmpty()) {
            log.info("Feed preference {} changed for user {} with the feed-reset budget spent; the unseen feed stays "
                    + "and new entries queue after it", change, userId);
            return false;
        }
        log.debug("Feed preference {} changed for user {}: {} unseen entries deleted", change, userId,
                deleted.getAsInt());
        return true;
    }

    private void startRefillAfterCommit(UUID userId) {
        if (!TransactionSynchronizationManager.isSynchronizationActive()) {
            feedGenerationService.startBackgroundRefill(userId);
            return;
        }
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                feedGenerationService.startBackgroundRefill(userId);
            }
        });
    }
}
