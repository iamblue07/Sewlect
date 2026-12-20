package com.sewlect.feed.service;

import com.sewlect.common.ratelimit.RateLimitPolicy;
import com.sewlect.common.ratelimit.RateLimiter;
import com.sewlect.feed.properties.FeedProperties;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.enums.FeedPreferenceChange;
import com.sewlect.identity.enums.Sex;
import com.sewlect.identity.service.UserProfileQueryService;
import com.sewlect.identity.service.UserStylePreferenceQueryService;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;
import org.mockito.InOrder;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.time.Duration;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.inOrder;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class FeedPreferenceResetServiceTest {

    private static final int RESET_BUDGET = 20;

    @Mock
    private FeedEntryPersistenceService feedEntryPersistenceService;

    @Mock
    private FeedGenerationService feedGenerationService;

    @Mock
    private UserProfileQueryService userProfileQueryService;

    @Mock
    private UserStylePreferenceQueryService userStylePreferenceQueryService;

    @Mock
    private RateLimiter rateLimiter;

    private FeedPreferenceResetService service;
    private final UUID userId = UUID.randomUUID();

    @BeforeEach
    void setUp() {
        service = new FeedPreferenceResetService(
                new FeedResetService(feedEntryPersistenceService, new FeedProperties(20, 30, 300000, RESET_BUDGET, 60, Duration.ofHours(1), Duration.ofHours(1)), rateLimiter),
                feedGenerationService, userProfileQueryService, userStylePreferenceQueryService);
    }

    @AfterEach
    void tearDown() {
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.clearSynchronization();
        }
    }

    @Test
    void firstStyles_startsARefillAndClearsNothing() {
        onboarded(Sex.FEMALE, Set.of(UUID.randomUUID()));

        assertThat(service.feedPreferencesChanged(userId, FeedPreferenceChange.FIRST_STYLES)).isFalse();

        verify(feedGenerationService).startBackgroundRefill(userId);
        verifyNoInteractions(feedEntryPersistenceService, rateLimiter);
    }

    @Test
    void changedStyles_clearTheUnseenFeedThenRefill() {
        resetAllowed(true);

        assertThat(service.feedPreferencesChanged(userId, FeedPreferenceChange.STYLES)).isTrue();

        clearedThenRefilled();
    }

    @Test
    void aChangedBudget_clearsTheUnseenFeedThenRefills() {
        onboarded(Sex.MALE, Set.of(UUID.randomUUID()));
        resetAllowed(true);

        assertThat(service.feedPreferencesChanged(userId, FeedPreferenceChange.BUDGET)).isTrue();

        clearedThenRefilled();
    }

    @Test
    void aChangedSeasonChoice_clearsTheUnseenFeedThenRefills() {
        resetAllowed(true);

        assertThat(service.feedPreferencesChanged(userId, FeedPreferenceChange.SEASON)).isTrue();

        clearedThenRefilled();
    }

    @ParameterizedTest
    @EnumSource(value = FeedPreferenceChange.class, names = {"BUDGET", "FIRST_STYLES"})
    void beforeTheSexIsSet_budgetAndFirstStylesDoNothing(FeedPreferenceChange change) {
        when(userProfileQueryService.getById(userId)).thenReturn(UserProfile.builder().userId(userId).build());

        assertThat(service.feedPreferencesChanged(userId, change)).isFalse();

        verifyNoInteractions(feedEntryPersistenceService, feedGenerationService, rateLimiter);
    }

    @Test
    void aBudgetBeforeAnyStyleIsPicked_doesNothing() {
        onboarded(Sex.OTHER, Set.of());

        assertThat(service.feedPreferencesChanged(userId, FeedPreferenceChange.BUDGET)).isFalse();

        verifyNoInteractions(feedEntryPersistenceService, feedGenerationService, rateLimiter);
    }

    @Test
    void withTheSharedResetBudgetSpent_keepsTheFeedAndStillRefills() {
        resetAllowed(false);

        assertThat(service.feedPreferencesChanged(userId, FeedPreferenceChange.STYLES)).isFalse();

        verify(feedEntryPersistenceService, never()).deleteUnseen(userId);
        verify(feedGenerationService).startBackgroundRefill(userId);
    }

    @Test
    void insideATransaction_theRefillWaitsForTheCommit() {
        resetAllowed(true);
        TransactionSynchronizationManager.initSynchronization();

        service.feedPreferencesChanged(userId, FeedPreferenceChange.SEASON);

        verifyNoInteractions(feedGenerationService);
        TransactionSynchronizationManager.getSynchronizations().forEach(TransactionSynchronization::afterCommit);
        verify(feedGenerationService).startBackgroundRefill(userId);
    }

    private void onboarded(Sex sex, Set<UUID> styleTagIds) {
        when(userProfileQueryService.getById(userId))
                .thenReturn(UserProfile.builder().userId(userId).sex(sex).build());
        when(userStylePreferenceQueryService.findPreferredStyleTagIds(userId)).thenReturn(styleTagIds);
    }

    private void resetAllowed(boolean allowed) {
        when(rateLimiter.tryConsume(userId.toString(),
                new RateLimitPolicy("feed-reset", RESET_BUDGET, Duration.ofHours(1)))).thenReturn(allowed);
    }

    private void clearedThenRefilled() {
        InOrder order = inOrder(feedEntryPersistenceService, feedGenerationService);
        order.verify(feedEntryPersistenceService).deleteUnseen(userId);
        order.verify(feedGenerationService).startBackgroundRefill(userId);
    }
}
