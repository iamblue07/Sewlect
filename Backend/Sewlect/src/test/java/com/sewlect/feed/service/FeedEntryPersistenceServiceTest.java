package com.sewlect.feed.service;

import com.sewlect.feed.dto.FeedCursor;
import com.sewlect.feed.entity.FeedEntry;
import com.sewlect.feed.enums.FeedSource;
import com.sewlect.feed.repository.FeedEntryRepository;
import com.sewlect.outfit.entity.Outfit;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InOrder;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Limit;

import java.math.BigDecimal;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.inOrder;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class FeedEntryPersistenceServiceTest {

    private static final Clock FIXED_CLOCK = Clock.fixed(Instant.parse("2026-12-17T10:00:00Z"), ZoneOffset.UTC);
    private static final LocalDateTime NOW = LocalDateTime.of(2026, 12, 17, 10, 0);

    @Mock
    private FeedEntryRepository feedEntryRepository;

    private FeedEntryPersistenceService service;
    private final UUID userId = UUID.randomUUID();

    @BeforeEach
    void setUp() {
        service = new FeedEntryPersistenceService(feedEntryRepository, FIXED_CLOCK);
    }

    @Test
    void enqueue_locksTheQueueThenInsertsInTheGivenOrderAndCountsTheInserted() {
        Outfit first = Outfit.builder().id(UUID.randomUUID()).build();
        Outfit second = Outfit.builder().id(UUID.randomUUID()).build();
        Map<UUID, BigDecimal> scores = Map.of(first.getId(), new BigDecimal("0.9000"),
                second.getId(), new BigDecimal("0.4000"));
        when(feedEntryRepository.insertIfAbsent(any(), eq(userId), eq(first.getId()), any(), any(), any())).thenReturn(1);
        when(feedEntryRepository.insertIfAbsent(any(), eq(userId), eq(second.getId()), any(), any(), any())).thenReturn(0);

        Map<UUID, FeedSource> sources = Map.of(first.getId(), FeedSource.NEW_STYLES,
                second.getId(), FeedSource.LIKED_BY_OTHERS);

        int saved = service.enqueue(userId, List.of(first, second), scores, sources);

        assertThat(saved).isEqualTo(1);
        InOrder order = inOrder(feedEntryRepository);
        order.verify(feedEntryRepository).lockQueue(userId);
        order.verify(feedEntryRepository).insertIfAbsent(any(), eq(userId), eq(first.getId()),
                eq(new BigDecimal("0.9000")), eq("NEW_STYLES"), eq(NOW));
        order.verify(feedEntryRepository).insertIfAbsent(any(), eq(userId), eq(second.getId()),
                eq(new BigDecimal("0.4000")), eq("LIKED_BY_OTHERS"), eq(NOW));
    }

    @Test
    void enqueue_nothingToQueue_takesNoLock() {
        assertThat(service.enqueue(userId, List.of(), Map.of(), Map.of())).isZero();

        verifyNoInteractions(feedEntryRepository);
    }

    @Test
    void takePage_noCursor_locksReadsTheFirstUnseenAndMarksThemShown() {
        FeedEntry first = entry(1);
        FeedEntry second = entry(2);
        when(feedEntryRepository.findFirstUnseen(userId, Limit.of(20))).thenReturn(List.of(first, second));

        List<FeedEntry> page = service.takePage(userId, null, 20);

        assertThat(page).containsExactly(first, second);
        InOrder order = inOrder(feedEntryRepository);
        order.verify(feedEntryRepository).lockQueue(userId);
        order.verify(feedEntryRepository).findFirstUnseen(userId, Limit.of(20));
        order.verify(feedEntryRepository).markShown(List.of(first.getId(), second.getId()), NOW);
    }

    @Test
    void takePage_aCursor_readsAfterItsPosition() {
        FeedEntry next = entry(43);
        when(feedEntryRepository.findUnseenAfter(userId, 42L, Limit.of(20))).thenReturn(List.of(next));

        assertThat(service.takePage(userId, new FeedCursor(42), 20)).containsExactly(next);

        verify(feedEntryRepository, never()).findFirstUnseen(any(), any());
    }

    @Test
    void takePage_emptyPage_marksNothing() {
        when(feedEntryRepository.findFirstUnseen(userId, Limit.of(20))).thenReturn(List.of());

        assertThat(service.takePage(userId, null, 20)).isEmpty();

        verify(feedEntryRepository, never()).markShown(any(), any());
    }

    @Test
    void countWaiting_noCursor_countsEveryUnseenEntry() {
        when(feedEntryRepository.countByUserIdAndShownAtIsNull(userId)).thenReturn(7L);

        assertThat(service.countWaiting(userId, null)).isEqualTo(7);
    }

    @Test
    void countWaiting_aCursor_countsOnlyTheUnseenEntriesAfterIt() {
        when(feedEntryRepository.countByUserIdAndShownAtIsNullAndPositionGreaterThan(userId, 42L)).thenReturn(3L);

        assertThat(service.countWaiting(userId, new FeedCursor(42))).isEqualTo(3);
    }

    @Test
    void deleteUnseenForOutfits_noOutfits_touchesNothing() {
        assertThat(service.deleteUnseenForOutfits(List.of())).isZero();

        verifyNoInteractions(feedEntryRepository);
    }

    @Test
    void deleteUnseen_delegatesToTheRepository() {
        when(feedEntryRepository.deleteByUserIdAndShownAtIsNull(userId)).thenReturn(4);

        assertThat(service.deleteUnseen(userId)).isEqualTo(4);
    }

    private FeedEntry entry(long position) {
        return FeedEntry.builder().id(UUID.randomUUID()).rankScore(new BigDecimal("0.5000")).position(position).build();
    }
}
