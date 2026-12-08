package com.sewlect.migration;

import com.sewlect.support.AbstractPostgresIntegrationTest;
import org.flywaydb.core.Flyway;
import org.jspecify.annotations.Nullable;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;

import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class V29AuditScopeAndWatchesMigrationTest extends AbstractPostgresIntegrationTest {

    private DriverManagerDataSource dataSource;
    private JdbcTemplate jdbc;

    @BeforeEach
    void setUp() {
        String database = "v29_" + UUID.randomUUID().toString().replace("-", "");
        new JdbcTemplate(new DriverManagerDataSource(POSTGRES.getJdbcUrl(), POSTGRES.getUsername(),
                POSTGRES.getPassword())).execute("CREATE DATABASE " + database);
        String url = POSTGRES.getJdbcUrl().replaceFirst("/[^/?]+(\\?|$)", "/" + database + "$1");
        dataSource = new DriverManagerDataSource(url, POSTGRES.getUsername(), POSTGRES.getPassword());
        jdbc = new JdbcTemplate(dataSource);
        flyway("28").migrate();
    }

    @Test
    void v29_makesExistingWatchesAccessoriesAndLeavesOtherRoleLessProductsAlone() {
        UUID watch = insertProduct("Watches", null, null);
        UUID auditedWatch = insertProduct("Watches", null, LocalDateTime.of(2026, 12, 5, 9, 0));
        UUID socks = insertProduct("Socks", null, null);
        UUID shirt = insertProduct("Shirts", "TOP", null);

        flyway("29").migrate();

        assertThat(role(watch)).isEqualTo("ACCESSORY");
        assertThat(role(auditedWatch)).isEqualTo("ACCESSORY");
        assertThat(role(socks)).isNull();
        assertThat(role(shirt)).isEqualTo("TOP");
        assertThat(jdbc.queryForObject("SELECT audited_at FROM products WHERE id = ?", Timestamp.class, auditedWatch))
                .isEqualTo(Timestamp.valueOf(LocalDateTime.of(2026, 12, 5, 9, 0)));
    }

    @Test
    void v29_recreatesThePendingIndexWithTheRoleInItsPredicate() {
        flyway("29").migrate();

        String definition = jdbc.queryForObject(
                "SELECT indexdef FROM pg_indexes WHERE indexname = 'idx_products_audit_pending'", String.class);

        assertThat(definition).contains("audited_at IS NULL", "retired_at IS NULL", "description IS NOT NULL",
                "garment_role IS NOT NULL");
    }

    private Flyway flyway(String target) {
        return Flyway.configure()
                .dataSource(dataSource)
                .locations("classpath:db/migration")
                .target(target)
                .load();
    }

    private UUID insertProduct(String articleType, @Nullable String role, @Nullable LocalDateTime auditedAt) {
        UUID id = UUID.randomUUID();
        jdbc.update("""
                        INSERT INTO products (id, external_id, article_type, garment_role, description, audited_at,
                            created_at)
                        VALUES (?, ?, ?, ?, 'A product', ?, now())
                        """, id, id.toString(), articleType, role,
                auditedAt != null ? Timestamp.valueOf(auditedAt) : null);
        return id;
    }

    private @Nullable String role(UUID productId) {
        return jdbc.queryForObject("SELECT garment_role FROM products WHERE id = ?", String.class, productId);
    }
}
