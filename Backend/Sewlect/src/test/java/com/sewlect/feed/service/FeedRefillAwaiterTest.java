package com.sewlect.feed.service;

import com.sewlect.feed.enums.RefillWait;
import com.sewlect.feed.properties.FeedFirstPageProperties;
import com.sewlect.feed.support.InMemoryFeedRefillGuard;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class FeedRefillAwaiterTest {

    private static final long WAIT_MS = 60;

    @Mock
    private FeedEntryPersistenceService feedEntryPersistenceService;

    private InMemoryFeedRefillGuard guard;
    private FeedRefillAwaiter awaiter;
    private final UUID userId = UUID.randomUUID();

    @BeforeEach
    void setUp() {
        guard = new InMemoryFeedRefillGuard();
        awaiter = new FeedRefillAwaiter(guard, feedEntryPersistenceService, new FeedFirstPageProperties(WAIT_MS, 1));
    }

    @Test
    void withNoRefillRunning_returnsAtOnce() {
        assertThat(awaiter.await(userId, null)).isEqualTo(RefillWait.NO_REFILL);
    }

    @Test
    void returnsAsSoonAsTheRunningRefillQueuesSomething() {
        guard.tryClaim(userId);
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenReturn(0L, 0L, 5L);

        assertThat(awaiter.await(userId, null)).isEqualTo(RefillWait.ENTRIES_WAITING);
    }

    @Test
    void givesUpAfterTheConfiguredWait() {
        guard.tryClaim(userId);
        long start = System.nanoTime();

        RefillWait result = awaiter.await(userId, null);

        assertThat(result).isEqualTo(RefillWait.STILL_EMPTY);
        assertThat((System.nanoTime() - start) / 1_000_000).isGreaterThanOrEqualTo(WAIT_MS);
    }

    @Test
    void stopsWaitingWhenTheRefillEndsWithNothing() {
        guard.tryClaim(userId);
        when(feedEntryPersistenceService.countWaiting(userId, null)).thenAnswer(invocation -> {
            guard.release(userId);
            return 0L;
        });

        assertThat(awaiter.await(userId, null)).isEqualTo(RefillWait.STILL_EMPTY);
    }
}
