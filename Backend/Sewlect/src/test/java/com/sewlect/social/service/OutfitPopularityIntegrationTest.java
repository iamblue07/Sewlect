package com.sewlect.social.service;

import com.sewlect.common.config.CommonBeansConfig;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.social.domain.PopularitySummary;
import com.sewlect.social.entity.OutfitPopularity;
import com.sewlect.social.repository.OutfitPopularityRepository;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.context.annotation.Import;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@DataJpaTest
@Import({JpaAuditingConfig.class, CommonBeansConfig.class, OutfitPopularityService.class,
        PopularOutfitQueryService.class})
class OutfitPopularityIntegrationTest extends AbstractPostgresIntegrationTest {

    private static final BigDecimal CEILING = new BigDecimal("100");

    @Autowired
    private OutfitPopularityService popularityService;

    @Autowired
    private PopularOutfitQueryService queryService;

    @Autowired
    private OutfitPopularityRepository repository;

    @Autowired
    private EntityManager entityManager;

    private final List<UUID> mine = new ArrayList<>();
    private UUID userId;

    @BeforeEach
    void setUp() {
        userId = insertUser();
    }

    @Test
    void refresh_countsEveryLikeAndTheRecentOnes() {
        UUID outfitId = outfit(product("10", null));
        like(outfitId, 1);
        like(outfitId, 29);
        like(outfitId, 40);
        interact(insertUser(), outfitId, "SAVE", 1);

        popularityService.refresh();

        assertThat(row(outfitId)).extracting(OutfitPopularity::getLikesTotal, OutfitPopularity::getLikesRecent)
                .containsExactly(3, 2);
    }

    @Test
    void refresh_twice_keepsOneRowPerOutfitWithTheSameCounts() {
        UUID outfitId = outfit(product("10", null));
        like(outfitId, 1);

        popularityService.refresh();
        popularityService.refresh();

        assertThat(repository.findAll()).filteredOn(row -> mine.contains(row.getOutfitId())).singleElement()
                .extracting(OutfitPopularity::getLikesTotal).isEqualTo(1);
    }

    @Test
    void refresh_afterAnUnlike_dropsTheCountAndThenTheRow() {
        UUID outfitId = outfit(product("10", null));
        UUID first = like(outfitId, 1);
        UUID second = like(outfitId, 2);
        popularityService.refresh();

        unlike(first, outfitId);
        popularityService.refresh();
        assertThat(row(outfitId).getLikesTotal()).isEqualTo(1);

        unlike(second, outfitId);
        popularityService.refresh();
        assertThat(repository.findById(outfitId)).isEmpty();
    }

    @Test
    void candidates_needTheMinimumOfRecentLikesAndComeMostLikedFirst() {
        UUID oneRecent = liked(outfit(product("10", null)), 1, 5);
        UUID two = liked(outfit(product("10", null)), 2, 0);
        UUID three = liked(outfit(product("10", null)), 3, 0);
        UUID twoWithOlder = liked(outfit(product("10", null)), 2, 1);
        popularityService.refresh();

        assertThat(candidates()).containsExactly(three, twoWithOlder, two).doesNotContain(oneRecent);
    }

    @Test
    void candidates_leaveOutWhatTheShopperLikedOrAlreadyHasInTheFeed() {
        UUID own = liked(outfit(product("10", null)), 2, 0);
        interact(userId, own, "LIKE", 1);
        UUID seen = liked(outfit(product("10", null)), 2, 0);
        queue(seen, LocalDateTime.now(ZoneOffset.UTC));
        UUID waiting = liked(outfit(product("10", null)), 2, 0);
        queue(waiting, null);
        UUID fresh = liked(outfit(product("10", null)), 2, 0);
        popularityService.refresh();

        assertThat(candidates()).containsExactly(fresh);
    }

    @Test
    void candidates_leaveOutAnOutfitWithAPieceOverTheCeiling() {
        UUID dear = liked(outfit(product("10", null), product("101", null)), 2, 0);
        UUID cheap = liked(outfit(product("100", null)), 2, 0);
        popularityService.refresh();

        assertThat(candidates()).containsExactly(cheap).doesNotContain(dear);
    }

    @ParameterizedTest
    @ValueSource(strings = {"retired_at = now()", "wear_profiled_at = NULL", "open_retire = true",
            "audited_at = NULL"})
    void candidates_leaveOutAnOutfitWithAPieceThatIsNotReady(String defect) {
        UUID broken = liked(outfit(product("10", null), product("10", defect)), 2, 0);
        UUID sound = liked(outfit(product("10", null)), 2, 0);
        popularityService.refresh();

        assertThat(candidates()).containsExactly(sound).doesNotContain(broken);
    }

    @Test
    void summary_countsThePopularOutfitsAndWhenTheyWereCounted() {
        long before = queryService.summary(2).popularOutfits();
        liked(outfit(product("10", null)), 2, 0);
        liked(outfit(product("10", null)), 1, 3);

        popularityService.refresh();
        PopularitySummary summary = queryService.summary(2);

        assertThat(summary.popularOutfits()).isEqualTo(before + 1);
        assertThat(summary.refreshedAt()).isNotNull();
    }

    private List<UUID> candidates() {
        return queryService.findCandidateOutfitIds(userId, CEILING, 2, 100).stream()
                .filter(mine::contains).toList();
    }

    private OutfitPopularity row(UUID outfitId) {
        return repository.findById(outfitId).orElseThrow();
    }

    private UUID liked(UUID outfitId, int recent, int old) {
        for (int i = 0; i < recent; i++) {
            like(outfitId, 1);
        }
        for (int i = 0; i < old; i++) {
            like(outfitId, 40);
        }
        return outfitId;
    }

    private UUID like(UUID outfitId, int daysAgo) {
        UUID fan = insertUser();
        interact(fan, outfitId, "LIKE", daysAgo);
        return fan;
    }

    private void interact(UUID user, UUID outfitId, String type, int daysAgo) {
        entityManager.createNativeQuery("""
                        INSERT INTO user_outfit_interactions (id, user_id, outfit_id, interaction_type, created_at)
                        VALUES (gen_random_uuid(), :userId, :outfitId, :type, :createdAt)
                        """)
                .setParameter("userId", user)
                .setParameter("outfitId", outfitId)
                .setParameter("type", type)
                .setParameter("createdAt", LocalDateTime.now(ZoneOffset.UTC).minusDays(daysAgo))
                .executeUpdate();
    }

    private void unlike(UUID user, UUID outfitId) {
        entityManager.createNativeQuery(
                        "DELETE FROM user_outfit_interactions WHERE user_id = :userId AND outfit_id = :outfitId")
                .setParameter("userId", user)
                .setParameter("outfitId", outfitId)
                .executeUpdate();
    }

    private void queue(UUID outfitId, LocalDateTime shownAt) {
        entityManager.createNativeQuery("""
                        INSERT INTO feed_entries (id, user_id, outfit_id, rank_score, created_at, shown_at)
                        VALUES (gen_random_uuid(), :userId, :outfitId, 0.5, now(), CAST(:shownAt AS timestamp))
                        """)
                .setParameter("userId", userId)
                .setParameter("outfitId", outfitId)
                .setParameter("shownAt", shownAt == null ? null : shownAt.toString())
                .executeUpdate();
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

    private UUID outfit(UUID... productIds) {
        UUID id = UUID.randomUUID();
        entityManager.createNativeQuery("""
                        INSERT INTO outfits (id, source, item_set_hash, color_score, layering_score, structured_score,
                            embedding_score, compatibility_score, created_at)
                        VALUES (:id, 'PROFILE_GENERATED', :hash, 0.5, 0.5, 0.5, 0.5, 0.5, now())
                        """)
                .setParameter("id", id)
                .setParameter("hash", id.toString())
                .executeUpdate();
        for (UUID productId : productIds) {
            entityManager.createNativeQuery("""
                            INSERT INTO outfit_items (id, outfit_id, product_id, slot)
                            VALUES (gen_random_uuid(), :outfitId, :productId, 'TOP')
                            """)
                    .setParameter("outfitId", id)
                    .setParameter("productId", productId)
                    .executeUpdate();
        }
        mine.add(id);
        return id;
    }

    private UUID product(String price, String defect) {
        UUID id = UUID.randomUUID();
        entityManager.createNativeQuery("""
                        INSERT INTO products (id, external_id, article_type, garment_role, gender, base_price,
                            primary_color, description, text_embedding, audited_at, wear_profiled_at, warmth,
                            formality_level, pattern_level, tradition, layer_type, created_at)
                        VALUES (:id, :externalId, 'Shirts', 'TOP', 'Women', CAST(:price AS numeric), 'Black', 'piece',
                            (SELECT l2_normalize(CAST(array_agg(1.0) AS vector)) FROM generate_series(1, 2000)),
                            now(), now(), 'MEDIUM', 'CASUAL', 'PLAIN', 'WESTERN', 'COLLARED', now())
                        """)
                .setParameter("id", id)
                .setParameter("externalId", "popularity-" + id)
                .setParameter("price", price)
                .executeUpdate();
        if (defect != null) {
            entityManager.createNativeQuery("UPDATE products SET " + defect + " WHERE id = :id")
                    .setParameter("id", id)
                    .executeUpdate();
        }
        return id;
    }
}
