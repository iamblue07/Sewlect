package com.sewlect.migration;

import com.sewlect.support.AbstractPostgresIntegrationTest;
import org.flywaydb.core.Flyway;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;

import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class V28AuditedMarkerMigrationTest extends AbstractPostgresIntegrationTest {

    private DriverManagerDataSource dataSource;
    private JdbcTemplate jdbc;

    @BeforeEach
    void setUp() {
        String database = "v28_" + UUID.randomUUID().toString().replace("-", "");
        new JdbcTemplate(new DriverManagerDataSource(POSTGRES.getJdbcUrl(), POSTGRES.getUsername(),
                POSTGRES.getPassword())).execute("CREATE DATABASE " + database);
        String url = POSTGRES.getJdbcUrl().replaceFirst("/[^/?]+(\\?|$)", "/" + database + "$1");
        dataSource = new DriverManagerDataSource(url, POSTGRES.getUsername(), POSTGRES.getPassword());
        jdbc = new JdbcTemplate(dataSource);
        flyway("27").migrate();
    }

    @Test
    void v28_backfillsTheMarkerFromTheLatestAuditAndRemovesTheRetiredJudgeSetting() {
        UUID auditedTwice = insertProduct("A shirt");
        UUID neverAudited = insertProduct("A dress");
        insertAudit(auditedTwice, LocalDateTime.of(2026, 12, 1, 10, 0));
        insertAudit(auditedTwice, LocalDateTime.of(2026, 12, 5, 9, 30));
        jdbc.update("INSERT INTO ai_model_settings (role, model, previous_active, updated_at) VALUES (?, ?, false, now())",
                "CLASSIFIER", "typesafe/retired-judge");
        jdbc.update("INSERT INTO ai_model_settings (role, model, previous_active, updated_at) VALUES (?, ?, false, now())",
                "CHAT", "openai/gpt-oss-20b");

        flyway("28").migrate();

        assertThat(auditedAt(auditedTwice)).isEqualTo(LocalDateTime.of(2026, 12, 5, 9, 30));
        assertThat(auditedAt(neverAudited)).isNull();
        assertThat(jdbc.queryForList("SELECT role FROM ai_model_settings", String.class)).containsExactly("CHAT");
        assertThat(jdbc.queryForObject(
                "SELECT count(*) FROM pg_indexes WHERE indexname = 'idx_products_audit_pending'", Long.class))
                .isEqualTo(1);
    }

    @Test
    void v28_keepsAClassifierSettingOutsideTypesafe() {
        jdbc.update("INSERT INTO ai_model_settings (role, model, previous_active, updated_at) VALUES (?, ?, false, now())",
                "CLASSIFIER", "nace-ai/drex-max-v2");

        flyway("28").migrate();

        assertThat(jdbc.queryForList("SELECT model FROM ai_model_settings WHERE role = 'CLASSIFIER'", String.class))
                .containsExactly("nace-ai/drex-max-v2");
    }

    private Flyway flyway(String target) {
        return Flyway.configure()
                .dataSource(dataSource)
                .locations("classpath:db/migration")
                .target(target)
                .load();
    }

    private UUID insertProduct(String description) {
        UUID id = UUID.randomUUID();
        jdbc.update("INSERT INTO products (id, external_id, description, created_at) VALUES (?, ?, ?, now())",
                id, id.toString(), description);
        return id;
    }

    private void insertAudit(UUID productId, LocalDateTime createdAt) {
        jdbc.update("""
                INSERT INTO catalog_audits (id, product_id, classifier_model, thresholds, scores, suggestions, score,
                    verdict, review_status, created_at)
                VALUES (?, ?, 'typesafe/retired-judge', '{}', '{}', '[]', 0.9, 'OK', 'DISMISSED', ?)
                """, UUID.randomUUID(), productId, Timestamp.valueOf(createdAt));
    }

    private LocalDateTime auditedAt(UUID productId) {
        Timestamp value = jdbc.queryForObject("SELECT audited_at FROM products WHERE id = ?", Timestamp.class,
                productId);
        return value != null ? value.toLocalDateTime() : null;
    }
}
