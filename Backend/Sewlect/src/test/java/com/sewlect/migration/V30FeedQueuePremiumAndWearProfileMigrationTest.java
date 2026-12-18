package com.sewlect.migration;

import com.sewlect.support.AbstractPostgresIntegrationTest;
import org.flywaydb.core.Flyway;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class V30FeedQueuePremiumAndWearProfileMigrationTest extends AbstractPostgresIntegrationTest {

    private static final LocalDateTime EARLY = LocalDateTime.of(2026, 12, 1, 9, 0);
    private static final LocalDateTime LATE = LocalDateTime.of(2026, 12, 2, 9, 0);

    private DriverManagerDataSource dataSource;
    private JdbcTemplate jdbc;

    @BeforeEach
    void setUp() {
        String database = "v30_" + UUID.randomUUID().toString().replace("-", "");
        new JdbcTemplate(new DriverManagerDataSource(POSTGRES.getJdbcUrl(), POSTGRES.getUsername(),
                POSTGRES.getPassword())).execute("CREATE DATABASE " + database);
        String url = POSTGRES.getJdbcUrl().replaceFirst("/[^/?]+(\\?|$)", "/" + database + "$1");
        dataSource = new DriverManagerDataSource(url, POSTGRES.getUsername(), POSTGRES.getPassword());
        jdbc = new JdbcTemplate(dataSource);
        flyway("29").migrate();
    }

    @Test
    void v30_numbersTheExistingFeedByGenerationThenRankThenId() {
        UUID user = insertUser("USER");
        UUID other = insertUser("USER");
        UUID lateHigh = insertFeedEntry(user, LATE, "0.9000");
        UUID earlyLow = insertFeedEntry(user, EARLY, "0.2000");
        UUID earlyHigh = insertFeedEntry(user, EARLY, "0.8000");
        UUID otherUsers = insertFeedEntry(other, EARLY, "0.5000");

        flyway("30").migrate();

        List<UUID> order = jdbc.queryForList("SELECT id FROM feed_entries ORDER BY position", UUID.class);
        assertThat(order.indexOf(earlyHigh)).isLessThan(order.indexOf(otherUsers));
        assertThat(order.indexOf(otherUsers)).isLessThan(order.indexOf(earlyLow));
        assertThat(order.indexOf(earlyLow)).isLessThan(order.indexOf(lateHigh));
        assertThat(jdbc.queryForList("SELECT position FROM feed_entries ORDER BY position", Long.class))
                .containsExactly(1L, 2L, 3L, 4L);
        assertThat(jdbc.queryForObject("SELECT position FROM feed_entries WHERE id = ?", Long.class, lateHigh))
                .isEqualTo(4L);
    }

    @Test
    void v30_newEntriesContinueAfterTheBackFilledPositions() {
        UUID user = insertUser("USER");
        insertFeedEntry(user, EARLY, "0.5000");
        insertFeedEntry(user, EARLY, "0.4000");

        flyway("30").migrate();
        UUID added = insertFeedEntry(user, LATE, "0.9000");

        assertThat(jdbc.queryForObject("SELECT position FROM feed_entries WHERE id = ?", Long.class, added))
                .isEqualTo(3L);
    }

    @Test
    void v30_onAnEmptyFeed_startsAtOne() {
        flyway("30").migrate();
        UUID user = insertUser("USER");

        UUID first = insertFeedEntry(user, EARLY, "0.5000");

        assertThat(jdbc.queryForObject("SELECT position FROM feed_entries WHERE id = ?", Long.class, first))
                .isEqualTo(1L);
    }

    @Test
    void v30_replacesTheRankIndexWithThePositionIndex() {
        flyway("30").migrate();

        List<String> indexes = jdbc.queryForList(
                "SELECT indexname FROM pg_indexes WHERE tablename = 'feed_entries'", String.class);
        assertThat(indexes).contains("idx_feed_entries_user_position_unseen")
                .doesNotContain("idx_feed_entries_user_rank_unseen");
        assertThat(jdbc.queryForObject("SELECT indexdef FROM pg_indexes WHERE indexname = "
                + "'idx_feed_entries_user_position_unseen'", String.class)).contains("shown_at IS NULL");
        assertThat(jdbc.queryForObject("SELECT is_nullable FROM information_schema.columns "
                + "WHERE table_name = 'feed_entries' AND column_name = 'position'", String.class)).isEqualTo("NO");
    }

    @Test
    void v30_existingUsersStartWithTheirFreeRender() {
        UUID user = insertUser("USER");

        flyway("30").migrate();

        assertThat(jdbc.queryForObject("SELECT free_tryon_request_id FROM users WHERE id = ?", UUID.class, user))
                .isNull();
    }

    @Test
    void v30_aDeletedFreeRender_isGivenBackAndAFreeRenderBelongsToOneUser() {
        flyway("30").migrate();
        UUID user = insertUser("USER");
        UUID other = insertUser("USER");
        UUID request = insertTryonRequest(user);
        jdbc.update("UPDATE users SET free_tryon_request_id = ? WHERE id = ?", request, user);

        assertThatThrownBy(() -> jdbc.update("UPDATE users SET free_tryon_request_id = ? WHERE id = ?", request,
                other)).isInstanceOf(DataIntegrityViolationException.class);

        jdbc.update("DELETE FROM tryon_requests WHERE id = ?", request);
        assertThat(jdbc.queryForObject("SELECT free_tryon_request_id FROM users WHERE id = ?", UUID.class, user))
                .isNull();
    }

    @Test
    void v30_deletingAUserWithAClaimedFreeRender_works() {
        flyway("30").migrate();
        UUID user = insertUser("USER");
        UUID request = insertTryonRequest(user);
        jdbc.update("UPDATE users SET free_tryon_request_id = ? WHERE id = ?", request, user);

        jdbc.update("DELETE FROM users WHERE id = ?", user);

        assertThat(jdbc.queryForObject("SELECT count(*) FROM tryon_requests WHERE id = ?", Long.class, request))
                .isZero();
    }

    @Test
    void v30_dropsTheStoredOldDrexSelectionOnly() {
        jdbc.update("INSERT INTO ai_model_settings (role, model, updated_at) VALUES ('CLASSIFIER', "
                + "'nace-ai/drex-max', now())");
        jdbc.update("INSERT INTO ai_model_settings (role, model, updated_at) VALUES ('CHAT', "
                + "'openai/gpt-oss-120b', now())");

        flyway("30").migrate();

        assertThat(jdbc.queryForList("SELECT role FROM ai_model_settings", String.class)).containsExactly("CHAT");
    }

    @Test
    void v30_keepsAnotherStoredClassifier() {
        jdbc.update("INSERT INTO ai_model_settings (role, model, updated_at) VALUES ('CLASSIFIER', "
                + "'nace-ai/drex-max-v2', now())");

        flyway("30").migrate();

        assertThat(jdbc.queryForObject("SELECT model FROM ai_model_settings WHERE role = 'CLASSIFIER'", String.class))
                .isEqualTo("nace-ai/drex-max-v2");
    }

    @Test
    void v30_addsTheWearColumnsEmptyAndChecksThem() {
        UUID shirt = insertProduct("Shirts", "TOP");
        UUID jeans = insertProduct("Jeans", "BOTTOM");

        flyway("30").migrate();

        assertThat(jdbc.queryForObject("SELECT wear_profiled_at FROM products WHERE id = ?", Timestamp.class, shirt))
                .isNull();
        jdbc.update("UPDATE products SET warmth = 'ANY', formality_level = 'SMART', tradition = 'WESTERN', "
                + "pattern_level = 'BOLD', layer_type = 'COLLARED' WHERE id = ?", shirt);
        jdbc.update("UPDATE products SET garment_length = 'KNEE' WHERE id = ?", jeans);
        assertThatThrownBy(() -> jdbc.update("UPDATE products SET warmth = 'WARM' WHERE id = ?", shirt))
                .isInstanceOf(DataIntegrityViolationException.class);
        assertThatThrownBy(() -> jdbc.update("UPDATE products SET layer_type = 'COAT' WHERE id = ?", shirt))
                .isInstanceOf(DataIntegrityViolationException.class);
        assertThatThrownBy(() -> jdbc.update("UPDATE products SET layer_type = 'OPEN' WHERE id = ?", jeans))
                .isInstanceOf(DataIntegrityViolationException.class);
        assertThatThrownBy(() -> jdbc.update("UPDATE products SET garment_length = 'LONG' WHERE id = ?", shirt))
                .isInstanceOf(DataIntegrityViolationException.class);
        assertThatThrownBy(() -> jdbc.update("UPDATE products SET garment_role = 'TOP' WHERE id = ?", jeans))
                .isInstanceOf(DataIntegrityViolationException.class);
    }

    private Flyway flyway(String target) {
        return Flyway.configure()
                .dataSource(dataSource)
                .locations("classpath:db/migration")
                .target(target)
                .load();
    }

    private UUID insertUser(String role) {
        UUID id = UUID.randomUUID();
        jdbc.update("INSERT INTO users (id, email, password_hash, role, created_at) VALUES (?, ?, 'hash', ?, now())",
                id, id + "@sewlect.test", role);
        return id;
    }

    private UUID insertFeedEntry(UUID userId, LocalDateTime createdAt, String rankScore) {
        UUID outfit = UUID.randomUUID();
        jdbc.update("""
                        INSERT INTO outfits (id, source, item_set_hash, color_score, layering_score, structured_score,
                            embedding_score, created_at)
                        VALUES (?, 'PROFILE_GENERATED', ?, 0.5, 0.5, 0.5, 0.5, now())
                        """, outfit, outfit.toString());
        UUID id = UUID.randomUUID();
        jdbc.update("INSERT INTO feed_entries (id, user_id, outfit_id, rank_score, created_at) VALUES (?, ?, ?, ?, ?)",
                id, userId, outfit, new BigDecimal(rankScore), Timestamp.valueOf(createdAt));
        return id;
    }

    private UUID insertTryonRequest(UUID userId) {
        UUID id = UUID.randomUUID();
        jdbc.update("INSERT INTO tryon_requests (id, user_id, status, created_at) VALUES (?, ?, 'FAILED', now())",
                id, userId);
        return id;
    }

    private UUID insertProduct(String articleType, String role) {
        UUID id = UUID.randomUUID();
        jdbc.update("""
                        INSERT INTO products (id, external_id, article_type, garment_role, description, created_at)
                        VALUES (?, ?, ?, ?, 'A product', now())
                        """, id, id.toString(), articleType, role);
        return id;
    }
}
