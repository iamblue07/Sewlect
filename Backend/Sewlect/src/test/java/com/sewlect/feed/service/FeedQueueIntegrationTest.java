package com.sewlect.feed.service;

import com.sewlect.common.config.CommonBeansConfig;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.feed.enums.FeedSource;
import com.sewlect.feed.dto.FeedCursor;
import com.sewlect.feed.entity.FeedEntry;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.context.annotation.Import;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@DataJpaTest
@Import({JpaAuditingConfig.class, CommonBeansConfig.class, FeedEntryPersistenceService.class})
class FeedQueueIntegrationTest extends AbstractPostgresIntegrationTest {

    @Autowired
    private FeedEntryPersistenceService persistenceService;

    @Autowired
    private EntityManager entityManager;

    private final Map<UUID, BigDecimal> scores = new HashMap<>();
    private final Map<UUID, FeedSource> sources = new HashMap<>();
    private UUID userId;

    @BeforeEach
    void setUp() {
        userId = insertUser();
    }

    @Test
    void enqueue_keepsTheGivenRankOrderNotTheScoreOrder() {
        Outfit best = outfit("0.4000");
        Outfit second = outfit("0.9000");
        Outfit third = outfit("0.1000");

        assertThat(persistenceService.enqueue(userId, List.of(best, second, third), scores, sources)).isEqualTo(3);

        assertThat(persistenceService.takePage(userId, null, 10))
                .extracting(entry -> entry.getOutfit().getId())
                .containsExactly(best.getId(), second.getId(), third.getId());
    }

    @Test
    void aRefillBetweenPages_isServedAfterTheCurrentEntriesWithNothingSkipped() {
        List<Outfit> first = List.of(outfit("0.9000"), outfit("0.8000"), outfit("0.7000"), outfit("0.6000"));
        persistenceService.enqueue(userId, first, scores, sources);

        List<FeedEntry> pageOne = persistenceService.takePage(userId, null, 2);
        List<Outfit> refill = List.of(outfit("0.9900"), outfit("0.9800"));
        persistenceService.enqueue(userId, refill, scores, sources);
        List<FeedEntry> pageTwo = persistenceService.takePage(userId, cursorAfter(pageOne), 2);
        List<FeedEntry> pageThree = persistenceService.takePage(userId, cursorAfter(pageTwo), 2);
        List<FeedEntry> pageFour = persistenceService.takePage(userId, cursorAfter(pageThree), 2);

        assertThat(ids(pageOne)).containsExactly(first.get(0).getId(), first.get(1).getId());
        assertThat(ids(pageTwo)).containsExactly(first.get(2).getId(), first.get(3).getId());
        assertThat(ids(pageThree)).containsExactly(refill.get(0).getId(), refill.get(1).getId());
        assertThat(pageFour).isEmpty();
    }

    @Test
    void takePage_marksTheServedEntriesShownSoTheyAreNotServedAgain() {
        persistenceService.enqueue(userId, List.of(outfit("0.5000"), outfit("0.4000"), outfit("0.3000")), scores, sources);

        List<FeedEntry> pageOne = persistenceService.takePage(userId, null, 2);

        assertThat(persistenceService.countWaiting(userId, null)).isEqualTo(1);
        assertThat(ids(persistenceService.takePage(userId, null, 2))).hasSize(1)
                .doesNotContainAnyElementsOf(ids(pageOne));
    }

    @Test
    void countWaiting_afterACursor_countsOnlyLaterUnseenEntries() {
        persistenceService.enqueue(userId, List.of(outfit("0.5000"), outfit("0.4000"), outfit("0.3000")), scores, sources);
        List<FeedEntry> pageOne = persistenceService.takePage(userId, null, 1);

        assertThat(persistenceService.countWaiting(userId, cursorAfter(pageOne))).isEqualTo(2);
        assertThat(persistenceService.countWaiting(userId, new FeedCursor(Long.MAX_VALUE))).isZero();
        assertThat(persistenceService.countWaiting(userId, null)).isEqualTo(2);
    }

    @Test
    void enqueue_anOutfitAlreadyQueuedOrShown_isNotAddedAgain() {
        Outfit shown = outfit("0.9000");
        Outfit queued = outfit("0.8000");
        persistenceService.enqueue(userId, List.of(shown, queued), scores, sources);
        persistenceService.takePage(userId, null, 1);

        assertThat(persistenceService.enqueue(userId, List.of(shown, queued, outfit("0.1000")), scores, sources)).isEqualTo(1);
        assertThat(persistenceService.countWaiting(userId, null)).isEqualTo(2);
    }

    @Test
    void enqueue_storesEachEntrysSource() {
        Outfit mine = outfit("0.9000");
        Outfit liked = outfit("0.1000");
        sources.put(liked.getId(), FeedSource.LIKED_BY_OTHERS);

        persistenceService.enqueue(userId, List.of(mine, liked), scores, sources);

        assertThat(persistenceService.takePage(userId, null, 5))
                .extracting(FeedEntry::getSource)
                .containsExactly(FeedSource.FOR_YOU, FeedSource.LIKED_BY_OTHERS);
    }

    @Test
    void enqueue_nothing_touchesNothing() {
        assertThat(persistenceService.enqueue(userId, List.of(), scores, sources)).isZero();
    }

    @Test
    void takePage_aCursorPastTheEnd_isAnEmptyPage() {
        persistenceService.enqueue(userId, List.of(outfit("0.5000")), scores, sources);

        assertThat(persistenceService.takePage(userId, new FeedCursor(Long.MAX_VALUE), 5)).isEmpty();
        assertThat(persistenceService.countWaiting(userId, null)).isEqualTo(1);
    }

    @Test
    void takePage_servesOnlyTheCallersQueue() {
        UUID other = insertUser();
        persistenceService.enqueue(other, List.of(outfit("0.9000")), scores, sources);
        Outfit mine = outfit("0.1000");
        persistenceService.enqueue(userId, List.of(mine), scores, sources);

        assertThat(ids(persistenceService.takePage(userId, null, 5))).containsExactly(mine.getId());
        assertThat(persistenceService.countWaiting(other, null)).isEqualTo(1);
    }

    @Test
    void deleteUnseen_keepsTheShownHistory() {
        Outfit shown = outfit("0.9000");
        persistenceService.enqueue(userId, List.of(shown, outfit("0.5000"), outfit("0.4000")), scores, sources);
        persistenceService.takePage(userId, null, 1);

        assertThat(persistenceService.deleteUnseen(userId)).isEqualTo(2);
        assertThat(persistenceService.countWaiting(userId, null)).isZero();
        assertThat(persistenceService.enqueue(userId, List.of(shown), scores, sources)).isZero();
    }

    @Test
    void aReEnqueueAfterAReset_isServedAfterTheOldCursor() {
        Outfit first = outfit("0.9000");
        persistenceService.enqueue(userId, List.of(first, outfit("0.5000")), scores, sources);
        List<FeedEntry> pageOne = persistenceService.takePage(userId, null, 1);
        persistenceService.deleteUnseen(userId);
        Outfit fresh = outfit("0.1000");
        persistenceService.enqueue(userId, List.of(fresh), scores, sources);

        assertThat(ids(persistenceService.takePage(userId, cursorAfter(pageOne), 5))).containsExactly(fresh.getId());
    }

    private static FeedCursor cursorAfter(List<FeedEntry> page) {
        return new FeedCursor(page.getLast().getPosition());
    }

    private static List<UUID> ids(List<FeedEntry> page) {
        return page.stream().map(entry -> entry.getOutfit().getId()).toList();
    }

    private Outfit outfit(String rankScore) {
        UUID id = UUID.randomUUID();
        entityManager.createNativeQuery("""
                        INSERT INTO outfits (id, source, item_set_hash, color_score, layering_score, structured_score,
                            embedding_score, created_at)
                        VALUES (:id, 'PROFILE_GENERATED', :hash, 0.5, 0.5, 0.5, 0.5, now())
                        """)
                .setParameter("id", id)
                .setParameter("hash", id.toString())
                .executeUpdate();
        scores.put(id, new BigDecimal(rankScore));
        sources.put(id, FeedSource.FOR_YOU);
        return entityManager.find(Outfit.class, id);
    }

    private UUID insertUser() {
        UUID id = UUID.randomUUID();
        entityManager.createNativeQuery("""
                        INSERT INTO users (id, email, password_hash, role, created_at)
                        VALUES (:id, :email, 'hash', 'USER', now())
                        """)
                .setParameter("id", id)
                .setParameter("email", id + "@sewlect.test")
                .executeUpdate();
        return id;
    }
}
