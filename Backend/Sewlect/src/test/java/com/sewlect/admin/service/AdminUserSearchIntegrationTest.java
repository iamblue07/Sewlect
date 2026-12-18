package com.sewlect.admin.service;

import com.sewlect.admin.dto.AdminUserPageResponse;
import com.sewlect.admin.dto.AdminUserResponse;
import com.sewlect.common.config.CommonBeansConfig;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.identity.enums.Role;
import com.sewlect.identity.service.UserAdministrationService;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import com.sewlect.tryon.service.TryonUsageQueryService;
import jakarta.persistence.EntityManager;
import org.jspecify.annotations.Nullable;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.context.annotation.Import;
import org.springframework.data.domain.PageRequest;
import org.springframework.test.context.bean.override.mockito.MockitoBean;

import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.verify;

@DataJpaTest
@Import({JpaAuditingConfig.class, CommonBeansConfig.class, AdminUserService.class, UserAdministrationService.class,
        TryonUsageQueryService.class})
class AdminUserSearchIntegrationTest extends AbstractPostgresIntegrationTest {

    @MockitoBean
    private SecurityEventLogger securityEventLogger;

    @Autowired
    private AdminUserService adminUserService;

    @Autowired
    private EntityManager entityManager;

    @Test
    void search_matchesTheEmailPrefixOrderedByEmailWithItsDetails() {
        UUID bob = insertUser("zz-bob@sewlect.test", "PREMIUM");
        UUID ana = insertUser("zz-ana@sewlect.test", "USER");
        insertUser("zy-cleo@sewlect.test", "USER");
        insertProfile(ana, "Ana");
        UUID free = insertRequest(ana, "COMPLETE");
        insertRequest(ana, "COMPLETE");
        insertRequest(ana, "FAILED");
        insertRequest(bob, "PENDING");
        setFreeRequest(ana, free);
        flushAndClear();

        AdminUserPageResponse page = adminUserService.search("  ZZ-  ", PageRequest.of(0, 20));

        assertThat(page.items()).extracting(AdminUserResponse::email)
                .containsExactly("zz-ana@sewlect.test", "zz-bob@sewlect.test");
        AdminUserResponse first = page.items().getFirst();
        assertThat(first.displayName()).isEqualTo("Ana");
        assertThat(first.role()).isEqualTo(Role.USER);
        assertThat(first.completedTryons()).isEqualTo(2);
        assertThat(first.freeTryonUsed()).isTrue();
        assertThat(first.createdAt()).isNotNull();
        AdminUserResponse second = page.items().get(1);
        assertThat(second.displayName()).isNull();
        assertThat(second.completedTryons()).isZero();
        assertThat(second.freeTryonUsed()).isFalse();
        assertThat(page.totalElements()).isEqualTo(2);
    }

    @Test
    void search_wildcardsInTheQueryAreLiteral() {
        insertUser("qa_x@sewlect.test", "USER");
        insertUser("qabx@sewlect.test", "USER");
        insertUser("qa%y@sewlect.test", "USER");
        insertUser("qa!z@sewlect.test", "USER");
        flushAndClear();

        assertThat(emails(adminUserService.search("qa_", PageRequest.of(0, 20))))
                .containsExactly("qa_x@sewlect.test");
        assertThat(emails(adminUserService.search("qa%", PageRequest.of(0, 20))))
                .containsExactly("qa%y@sewlect.test");
        assertThat(emails(adminUserService.search("qa!", PageRequest.of(0, 20))))
                .containsExactly("qa!z@sewlect.test");
    }

    @Test
    void search_pages() {
        for (int index = 0; index < 5; index++) {
            insertUser("pg-" + index + "@sewlect.test", "USER");
        }
        flushAndClear();

        AdminUserPageResponse second = adminUserService.search("pg-", PageRequest.of(1, 2));

        assertThat(emails(second)).containsExactly("pg-2@sewlect.test", "pg-3@sewlect.test");
        assertThat(second.totalElements()).isEqualTo(5);
        assertThat(second.totalPages()).isEqualTo(3);
        assertThat(emails(adminUserService.search("pg-", PageRequest.of(3, 2)))).isEmpty();
    }

    @Test
    void changeRole_promotesAndDemotesAndLogsEachChange() {
        UUID admin = insertUser("admin-x@sewlect.test", "ADMIN");
        UUID user = insertUser("ana-x@sewlect.test", "USER");
        flushAndClear();

        assertThat(adminUserService.changeRole(admin, user, Role.PREMIUM).role()).isEqualTo(Role.PREMIUM);
        flushAndClear();
        assertThat(roleOf(user)).isEqualTo("PREMIUM");

        assertThat(adminUserService.changeRole(admin, user, Role.USER).role()).isEqualTo(Role.USER);
        flushAndClear();
        assertThat(roleOf(user)).isEqualTo("USER");
        verify(securityEventLogger).userRoleChanged(admin, user, "USER", "PREMIUM");
        verify(securityEventLogger).userRoleChanged(admin, user, "PREMIUM", "USER");
    }

    @Test
    void thePrefixSearch_canUseTheEmailIndex() {
        entityManager.createNativeQuery("SET LOCAL enable_seqscan = off").executeUpdate();

        @SuppressWarnings("unchecked")
        List<String> plan = entityManager.createNativeQuery(
                        "EXPLAIN SELECT id FROM users WHERE email LIKE 'ana!_x%' ESCAPE '!'")
                .getResultList();

        assertThat(String.join("\n", plan)).contains("idx_users_email_prefix");
    }

    private static List<String> emails(AdminUserPageResponse page) {
        return page.items().stream().map(AdminUserResponse::email).toList();
    }

    private UUID insertUser(String email, String role) {
        UUID id = UUID.randomUUID();
        entityManager.createNativeQuery("""
                        INSERT INTO users (id, email, password_hash, role, created_at)
                        VALUES (:id, :email, 'hash', :role, now())
                        """)
                .setParameter("id", id)
                .setParameter("email", email)
                .setParameter("role", role)
                .executeUpdate();
        return id;
    }

    private void insertProfile(UUID userId, String displayName) {
        entityManager.createNativeQuery("""
                        INSERT INTO user_profiles (user_id, display_name)
                        VALUES (:id, :name)
                        """)
                .setParameter("id", userId)
                .setParameter("name", displayName)
                .executeUpdate();
    }

    private UUID insertRequest(UUID userId, String status) {
        UUID id = UUID.randomUUID();
        entityManager.createNativeQuery("""
                        INSERT INTO tryon_requests (id, user_id, status, created_at)
                        VALUES (:id, :userId, :status, now())
                        """)
                .setParameter("id", id)
                .setParameter("userId", userId)
                .setParameter("status", status)
                .executeUpdate();
        return id;
    }

    private void setFreeRequest(UUID userId, UUID requestId) {
        entityManager.createNativeQuery("UPDATE users SET free_tryon_request_id = :request WHERE id = :id")
                .setParameter("request", requestId)
                .setParameter("id", userId)
                .executeUpdate();
    }

    private @Nullable String roleOf(UUID userId) {
        return (String) entityManager.createNativeQuery("SELECT role FROM users WHERE id = :id")
                .setParameter("id", userId)
                .getSingleResult();
    }

    private void flushAndClear() {
        entityManager.flush();
        entityManager.clear();
    }
}
