package com.sewlect.identity.repository;

import com.sewlect.common.config.CommonBeansConfig;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.identity.entity.User;
import com.sewlect.identity.enums.PhotoType;
import com.sewlect.identity.enums.Role;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.context.annotation.Import;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.LocalDateTime;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

import static org.assertj.core.api.Assertions.assertThat;

@DataJpaTest
@Import({JpaAuditingConfig.class, CommonBeansConfig.class})
@Transactional(propagation = Propagation.NOT_SUPPORTED)
class UserBodyPhotoUpsertIntegrationTest extends AbstractPostgresIntegrationTest {

    private static final LocalDateTime FIRST_UPLOAD = LocalDateTime.of(2026, 12, 19, 9, 0);

    @Autowired
    private UserBodyPhotoRepository photoRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private PlatformTransactionManager transactionManager;

    private User user;

    @AfterEach
    void removeTheUser() {
        photoRepository.deleteAll(photoRepository.findAllByUserId(user.getId()));
        userRepository.delete(user);
    }

    @Test
    void twoConcurrentConfirms_leaveOneRowWithTheLaterUpload() throws Exception {
        user = persistUser();
        TransactionTemplate transaction = new TransactionTemplate(transactionManager);
        CountDownLatch firstHasWritten = new CountDownLatch(1);
        CountDownLatch secondIsStarting = new CountDownLatch(1);

        CompletableFuture<Void> first = CompletableFuture.runAsync(() -> transaction.executeWithoutResult(status -> {
            upsert("first-key", FIRST_UPLOAD);
            firstHasWritten.countDown();
            await(secondIsStarting);
            pause();
        }));
        CompletableFuture<Void> second = CompletableFuture.runAsync(() -> {
            await(firstHasWritten);
            secondIsStarting.countDown();
            transaction.executeWithoutResult(status -> upsert("second-key", FIRST_UPLOAD.plusSeconds(1)));
        });
        CompletableFuture.allOf(first, second).get(30, TimeUnit.SECONDS);

        assertThat(photoRepository.findAllByUserId(user.getId())).singleElement().satisfies(photo -> {
            assertThat(photo.getStorageKey()).isEqualTo("second-key");
            assertThat(photo.getPhotoType()).isEqualTo(PhotoType.FRONT);
            assertThat(photo.getCreatedAt()).isEqualTo(FIRST_UPLOAD);
            assertThat(photo.getUpdatedAt()).isEqualTo(FIRST_UPLOAD.plusSeconds(1));
        });
    }

    private void upsert(String key, LocalDateTime uploadedAt) {
        photoRepository.upsertUpload(user.getId(), PhotoType.FRONT.name(), key, uploadedAt);
    }

    private static void await(CountDownLatch latch) {
        try {
            if (!latch.await(10, TimeUnit.SECONDS)) {
                throw new IllegalStateException("The other upload did not arrive");
            }
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException(e);
        }
    }

    private static void pause() {
        try {
            Thread.sleep(300);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException(e);
        }
    }

    private User persistUser() {
        return userRepository.save(User.builder()
                .email("photo-" + UUID.randomUUID() + "@example.com")
                .passwordHash("{noop}irrelevant")
                .role(Role.USER)
                .build());
    }
}
