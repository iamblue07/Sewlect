package com.sewlect.tryon.service;

import com.sewlect.common.config.CommonBeansConfig;
import com.sewlect.common.exception.PremiumRequiredException;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.identity.entity.User;
import com.sewlect.identity.enums.TryonAccess;
import com.sewlect.identity.repository.UserRepository;
import com.sewlect.identity.service.TryonEntitlementService;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.repository.OutfitRepository;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import com.sewlect.tryon.entity.TryonRequest;
import org.jspecify.annotations.Nullable;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import javax.sql.DataSource;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@DataJpaTest
@Transactional(propagation = Propagation.NOT_SUPPORTED)
@Import({JpaAuditingConfig.class, CommonBeansConfig.class, TryonPersistenceService.class,
        TryonEntitlementService.class, TryonUsageQueryService.class, TryonFreeRenderIntegrationTest.Beans.class})
class TryonFreeRenderIntegrationTest extends AbstractPostgresIntegrationTest {

    @TestConfiguration
    static class Beans {

        @Bean
        JdbcTemplate jdbcTemplate(DataSource dataSource) {
            return new JdbcTemplate(dataSource);
        }
    }

    @Autowired
    private TryonPersistenceService persistenceService;

    @Autowired
    private TryonEntitlementService entitlementService;

    @Autowired
    private TryonUsageQueryService usageQueryService;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private OutfitRepository outfitRepository;

    @Autowired
    private JdbcTemplate jdbc;

    private final List<UUID> users = new ArrayList<>();
    private Outfit outfit;

    @BeforeEach
    void setUp() {
        UUID outfitId = UUID.randomUUID();
        jdbc.update("""
                        INSERT INTO outfits (id, source, item_set_hash, color_score, layering_score, structured_score,
                            embedding_score, created_at)
                        VALUES (?, 'PROFILE_GENERATED', ?, 0.5, 0.5, 0.5, 0.5, now())
                        """, outfitId, outfitId.toString());
        outfit = outfitRepository.findById(outfitId).orElseThrow();
    }

    @AfterEach
    void tearDown() {
        users.forEach(id -> jdbc.update("DELETE FROM users WHERE id = ?", id));
        jdbc.update("DELETE FROM outfits WHERE id = ?", outfit.getId());
    }

    @Test
    void aUser_rendersOnceThenIsLocked() {
        User user = user("USER");
        assertThat(entitlementService.access(user.getId())).isEqualTo(TryonAccess.FREE_TRIAL);

        TryonRequest first = persistenceService.createPendingWithFreeClaim(user, outfit, List.of());

        assertThat(freeRequestOf(user)).isEqualTo(first.getId());
        assertThat(entitlementService.access(user.getId())).isEqualTo(TryonAccess.LOCKED);
        assertThatThrownBy(() -> persistenceService.createPendingWithFreeClaim(user, outfit, List.of()))
                .isInstanceOf(PremiumRequiredException.class)
                .hasMessage(PremiumRequiredException.TRYON_MESSAGE);
        assertThat(requestsOf(user)).isEqualTo(1);
    }

    @Test
    void twoFreeSubmitsAtOnce_leaveExactlyOneRender() throws Exception {
        User user = user("USER");
        CountDownLatch start = new CountDownLatch(1);
        Callable<UUID> submit = () -> {
            start.await();
            return persistenceService.createPendingWithFreeClaim(user, outfit, List.of()).getId();
        };
        List<Throwable> failures = new ArrayList<>();
        List<UUID> created = new ArrayList<>();
        try (ExecutorService pool = Executors.newFixedThreadPool(2)) {
            Future<UUID> one = pool.submit(submit);
            Future<UUID> two = pool.submit(submit);
            start.countDown();
            for (Future<UUID> future : List.of(one, two)) {
                try {
                    created.add(future.get(30, TimeUnit.SECONDS));
                } catch (ExecutionException exception) {
                    failures.add(exception.getCause());
                }
            }
        }

        assertThat(created).hasSize(1);
        assertThat(failures).singleElement().isInstanceOf(PremiumRequiredException.class);
        assertThat(requestsOf(user)).isEqualTo(1);
        assertThat(freeRequestOf(user)).isEqualTo(created.getFirst());
    }

    @Test
    void aFailedFreeRender_isGivenBack() {
        User user = user("USER");
        TryonRequest request = persistenceService.createPendingWithFreeClaim(user, outfit, List.of());

        assertThat(persistenceService.markRequestFailed(request.getId(), "The render failed")).isTrue();

        assertThat(freeRequestOf(user)).isNull();
        assertThat(entitlementService.access(user.getId())).isEqualTo(TryonAccess.FREE_TRIAL);
        assertThat(persistenceService.markRequestFailed(request.getId(), "Again")).isFalse();
    }

    @Test
    void aFailureAfterProcessingStarted_alsoGivesTheRenderBack() {
        User user = user("USER");
        TryonRequest request = persistenceService.createPendingWithFreeClaim(user, outfit, List.of());
        persistenceService.markRequestProcessing(request.getId());

        assertThat(persistenceService.markRequestFailed(request.getId(), "The sweeper gave up")).isTrue();

        assertThat(entitlementService.access(user.getId())).isEqualTo(TryonAccess.FREE_TRIAL);
    }

    @Test
    void aCompletedFreeRender_staysUsedEvenIfAFailureArrivesLate() {
        User user = user("USER");
        TryonRequest request = persistenceService.createPendingWithFreeClaim(user, outfit, List.of());
        persistenceService.markRequestComplete(request.getId(), "tryons/result.png");

        assertThat(persistenceService.markRequestFailed(request.getId(), "Late")).isFalse();

        assertThat(freeRequestOf(user)).isEqualTo(request.getId());
        assertThat(entitlementService.access(user.getId())).isEqualTo(TryonAccess.LOCKED);
        assertThat(usageQueryService.countCompletedByUser(List.of(user.getId()))).containsEntry(user.getId(), 1L);
    }

    @Test
    void aFailedPremiumRender_releasesNothingFromAnotherRequest() {
        User user = user("USER");
        TryonRequest free = persistenceService.createPendingWithFreeClaim(user, outfit, List.of());
        persistenceService.markRequestComplete(free.getId(), "tryons/result.png");
        jdbc.update("UPDATE users SET role = 'PREMIUM' WHERE id = ?", user.getId());
        TryonRequest paid = persistenceService.createPending(user, outfit, List.of());

        persistenceService.markRequestFailed(paid.getId(), "The render failed");

        assertThat(freeRequestOf(user)).isEqualTo(free.getId());
    }

    @Test
    void premiumAndAdmin_renderWithoutUsingTheFreeRender() {
        User premium = user("PREMIUM");
        User admin = user("ADMIN");

        assertThat(entitlementService.access(premium.getId())).isEqualTo(TryonAccess.PREMIUM);
        assertThat(entitlementService.access(admin.getId())).isEqualTo(TryonAccess.PREMIUM);
        persistenceService.createPending(premium, outfit, List.of());

        assertThat(freeRequestOf(premium)).isNull();
    }

    @Test
    void aRoleChange_appliesAtTheNextCheck() {
        User user = user("USER");
        persistenceService.createPendingWithFreeClaim(user, outfit, List.of());
        assertThat(entitlementService.access(user.getId())).isEqualTo(TryonAccess.LOCKED);

        jdbc.update("UPDATE users SET role = 'PREMIUM' WHERE id = ?", user.getId());
        assertThat(entitlementService.access(user.getId())).isEqualTo(TryonAccess.PREMIUM);

        jdbc.update("UPDATE users SET role = 'USER' WHERE id = ?", user.getId());
        assertThat(entitlementService.access(user.getId())).isEqualTo(TryonAccess.LOCKED);
    }

    @Test
    void deletingAUserWithAClaimedFreeRender_works() {
        User user = user("USER");
        persistenceService.createPendingWithFreeClaim(user, outfit, List.of());

        jdbc.update("DELETE FROM users WHERE id = ?", user.getId());

        assertThat(userRepository.findById(user.getId())).isEmpty();
        assertThat(requestsOf(user)).isZero();
    }

    private User user(String role) {
        UUID id = UUID.randomUUID();
        jdbc.update("INSERT INTO users (id, email, password_hash, role, created_at) VALUES (?, ?, 'hash', ?, now())",
                id, id + "@sewlect.test", role);
        users.add(id);
        return userRepository.findById(id).orElseThrow();
    }

    private @Nullable UUID freeRequestOf(User user) {
        return jdbc.queryForObject("SELECT free_tryon_request_id FROM users WHERE id = ?", UUID.class, user.getId());
    }

    private long requestsOf(User user) {
        Long count = jdbc.queryForObject("SELECT count(*) FROM tryon_requests WHERE user_id = ?", Long.class,
                user.getId());
        return count == null ? 0 : count;
    }
}
