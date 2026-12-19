package com.sewlect.feed.repository;

import com.sewlect.common.config.CommonBeansConfig;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.feed.enums.FeedSource;
import com.sewlect.feed.repository.FeedEntryRepository.RecentFeedItem;
import com.sewlect.feed.service.FeedEntryPersistenceService;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.context.annotation.Import;

import java.math.BigDecimal;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@DataJpaTest
@Import({JpaAuditingConfig.class, CommonBeansConfig.class, FeedEntryPersistenceService.class})
class FeedEntryRepositoryHistoryTest extends AbstractPostgresIntegrationTest {

    private static final UUID BEFORE_ALL = new UUID(0L, 0L);

    @Autowired
    private FeedEntryRepository repository;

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
    void findRecentItems_returnsThePiecesOfTheNewestQueuedOutfitsNewestFirst() {
        UUID shirt = insertProduct();
        UUID jeans = insertProduct();
        UUID dress = insertProduct();
        UUID boots = insertProduct();
        Outfit oldest = outfit(shirt, jeans);
        Outfit middle = outfit(dress, boots);
        Outfit newest = outfit(shirt, boots);
        persistenceService.enqueue(userId, List.of(oldest, middle), scores, sources);
        persistenceService.enqueue(userId, List.of(newest), scores, sources);

        List<RecentFeedItem> items = repository.findRecentItems(userId, 2);

        assertThat(items).extracting(RecentFeedItem::getOutfitId)
                .containsExactly(newest.getId(), newest.getId(), middle.getId(), middle.getId());
        assertThat(items).filteredOn(item -> item.getOutfitId().equals(newest.getId()))
                .extracting(RecentFeedItem::getProductId).containsExactlyInAnyOrder(shirt, boots);
    }

    @Test
    void findRecentItems_countsShownOutfitsTooAndOnlyTheCallersQueue() {
        UUID shirt = insertProduct();
        UUID jeans = insertProduct();
        Outfit shown = outfit(shirt, jeans);
        persistenceService.enqueue(userId, List.of(shown), scores, sources);
        persistenceService.takePage(userId, null, 1);
        persistenceService.enqueue(insertUser(), List.of(outfit(jeans, shirt)), scores, sources);

        assertThat(repository.findRecentItems(userId, 10)).extracting(RecentFeedItem::getOutfitId)
                .containsOnly(shown.getId());
    }

    @Test
    void unseenOutfitIds_arePagedByIdAcrossUsersAndSkipShownEntries() {
        UUID other = insertUser();
        Outfit shown = outfit();
        Outfit queuedTwice = outfit();
        Outfit queuedOnce = outfit();
        persistenceService.enqueue(userId, List.of(shown, queuedTwice), scores, sources);
        persistenceService.takePage(userId, null, 1);
        persistenceService.enqueue(other, List.of(queuedTwice, queuedOnce), scores, sources);
        List<UUID> expected = List.of(queuedTwice.getId(), queuedOnce.getId()).stream()
                .sorted(Comparator.comparing(UUID::toString)).toList();

        List<UUID> firstPage = repository.findUnseenOutfitIdsAfter(BEFORE_ALL, 1);
        List<UUID> secondPage = repository.findUnseenOutfitIdsAfter(firstPage.getFirst(), 5);

        assertThat(repository.countUnseenOutfits()).isEqualTo(2);
        assertThat(firstPage).containsExactly(expected.getFirst());
        assertThat(secondPage).containsExactly(expected.getLast());
        assertThat(repository.findUnseenOutfitIdsAfter(expected.getLast(), 5)).isEmpty();
    }

    @Test
    void theCleanupsDelete_removesOnlyUnseenEntriesOfTheGivenOutfitsAndKeepsLikesAndSaves() {
        UUID other = insertUser();
        Outfit broken = outfit();
        Outfit fine = outfit();
        persistenceService.enqueue(userId, List.of(broken, fine), scores, sources);
        persistenceService.takePage(userId, null, 1);
        persistenceService.enqueue(other, List.of(broken, fine), scores, sources);
        interact(userId, broken, "LIKE");
        interact(other, broken, "SAVE");

        int deleted = persistenceService.deleteUnseenForOutfits(List.of(broken.getId()));

        assertThat(deleted).isEqualTo(1);
        assertThat(entries(broken)).containsExactly(userId);
        assertThat(entries(fine)).containsExactlyInAnyOrder(userId, other);
        assertThat(((Number) entityManager.createNativeQuery(
                        "SELECT count(*) FROM user_outfit_interactions WHERE outfit_id = :outfitId")
                .setParameter("outfitId", broken.getId())
                .getSingleResult()).intValue()).isEqualTo(2);
    }

    private List<UUID> entries(Outfit outfit) {
        return entityManager.createNativeQuery("SELECT user_id FROM feed_entries WHERE outfit_id = :outfitId",
                        UUID.class)
                .setParameter("outfitId", outfit.getId())
                .getResultList();
    }

    private void interact(UUID user, Outfit outfit, String type) {
        entityManager.createNativeQuery("""
                        INSERT INTO user_outfit_interactions (id, user_id, outfit_id, interaction_type, created_at)
                        VALUES (:id, :userId, :outfitId, :type, now())
                        """)
                .setParameter("id", UUID.randomUUID())
                .setParameter("userId", user)
                .setParameter("outfitId", outfit.getId())
                .setParameter("type", type)
                .executeUpdate();
    }

    private Outfit outfit(UUID... productIds) {
        UUID id = UUID.randomUUID();
        entityManager.createNativeQuery("""
                        INSERT INTO outfits (id, source, item_set_hash, color_score, layering_score, structured_score,
                            embedding_score, created_at)
                        VALUES (:id, 'PROFILE_GENERATED', :hash, 0.5, 0.5, 0.5, 0.5, now())
                        """)
                .setParameter("id", id)
                .setParameter("hash", id.toString())
                .executeUpdate();
        for (UUID productId : productIds) {
            entityManager.createNativeQuery("""
                            INSERT INTO outfit_items (id, outfit_id, product_id, slot)
                            VALUES (:id, :outfitId, :productId, 'TOP')
                            """)
                    .setParameter("id", UUID.randomUUID())
                    .setParameter("outfitId", id)
                    .setParameter("productId", productId)
                    .executeUpdate();
        }
        scores.put(id, new BigDecimal("0.5000"));
        sources.put(id, FeedSource.FOR_YOU);
        sources.put(id, FeedSource.FOR_YOU);
        return entityManager.find(Outfit.class, id);
    }

    private UUID insertProduct() {
        UUID id = UUID.randomUUID();
        entityManager.createNativeQuery("""
                        INSERT INTO products (id, external_id, description, created_at)
                        VALUES (:id, :externalId, 'A product', now())
                        """)
                .setParameter("id", id)
                .setParameter("externalId", id.toString())
                .executeUpdate();
        return id;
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
