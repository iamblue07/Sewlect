package com.sewlect.identity.service;

import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.common.ratelimit.RateLimitPolicy;
import com.sewlect.common.ratelimit.RateLimiter;
import com.sewlect.common.storage.service.StorageService;
import com.sewlect.identity.dto.AccountResponse;
import com.sewlect.identity.dto.AvatarResponse;
import com.sewlect.identity.entity.User;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.enums.PhotoType;
import com.sewlect.identity.enums.Role;
import com.sewlect.identity.properties.PasswordChangeProperties;
import com.sewlect.identity.repository.UserProfileRepository;
import com.sewlect.identity.repository.UserRepository;
import com.sewlect.identity.repository.UserStylePreferenceRepository;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AccountServiceTest {

    @Mock
    private UserRepository userRepository;

    @Mock
    private UserProfileRepository userProfileRepository;

    @Mock
    private UserStylePreferenceRepository userStylePreferenceRepository;

    @Mock
    private PhotoService photoService;

    @Mock
    private AvatarService avatarService;

    @Mock
    private UserStorageContributor storageContributor;

    @Mock
    private StorageService storageService;

    @Mock
    private PasswordEncoder passwordEncoder;

    @Mock
    private RateLimiter rateLimiter;

    @Mock
    private SecurityEventLogger securityEventLogger;

    private AccountService accountService;
    private UUID userId;
    private User user;

    @BeforeEach
    void setUp() {
        accountService = new AccountService(userRepository, userProfileRepository, userStylePreferenceRepository,
                photoService, avatarService, List.of(storageContributor), storageService, passwordEncoder, rateLimiter,
                new PasswordChangeProperties(5, Duration.ofMinutes(15)), securityEventLogger);
        userId = UUID.randomUUID();
        user = User.builder().id(userId).email("a@sewlect.test").passwordHash("hash").role(Role.USER)
                .createdAt(LocalDateTime.of(2026, 1, 1, 0, 0)).build();
    }

    @AfterEach
    void tearDown() {
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.clearSynchronization();
        }
    }

    @Test
    void getAccount_includesTheAvatar() {
        UserProfile profile = UserProfile.builder().userId(userId).displayName("Ana").build();
        AvatarResponse avatar = new AvatarResponse("https://r2.test/avatar", Instant.parse("2026-12-06T10:00:00Z"));
        when(userRepository.findById(userId)).thenReturn(Optional.of(user));
        when(userProfileRepository.findById(userId)).thenReturn(Optional.of(profile));
        when(photoService.hasPhoto(userId, PhotoType.FRONT)).thenReturn(false);
        when(avatarService.findAvatar(profile)).thenReturn(Optional.of(avatar));

        AccountResponse response = accountService.getAccount(userId);

        assertThat(response.avatar()).isEqualTo(avatar);
    }

    @Test
    void getAccount_withoutAnAvatar_returnsNull() {
        UserProfile profile = UserProfile.builder().userId(userId).build();
        when(userRepository.findById(userId)).thenReturn(Optional.of(user));
        when(userProfileRepository.findById(userId)).thenReturn(Optional.of(profile));
        when(avatarService.findAvatar(profile)).thenReturn(Optional.empty());

        assertThat(accountService.getAccount(userId).avatar()).isNull();
    }

    @Test
    void deleteAccount_alsoDeletesTheAvatarObjectAfterCommit() {
        when(rateLimiter.tryConsume(anyString(), any(RateLimitPolicy.class))).thenReturn(true);
        when(userRepository.findById(userId)).thenReturn(Optional.of(user));
        when(passwordEncoder.matches("secret", "hash")).thenReturn(true);
        when(photoService.findStorageKeys(userId)).thenReturn(List.of("photos/front.jpg"));
        when(storageContributor.storageKeys(userId)).thenReturn(List.of("tryon/result.jpg"));
        TransactionSynchronizationManager.initSynchronization();

        accountService.deleteAccount(userId, "secret");
        TransactionSynchronizationManager.getSynchronizations().forEach(TransactionSynchronization::afterCommit);

        verify(userRepository).delete(user);
        verify(storageService).delete("photos/front.jpg");
        verify(storageService).delete("tryon/result.jpg");
        verify(storageService).delete("avatars/" + userId + ".jpg");
    }

    @Test
    void deleteAccount_keepsEveryStoredObjectWhenTheDeletionRollsBack() {
        when(rateLimiter.tryConsume(anyString(), any(RateLimitPolicy.class))).thenReturn(true);
        when(userRepository.findById(userId)).thenReturn(Optional.of(user));
        when(passwordEncoder.matches("secret", "hash")).thenReturn(true);
        when(photoService.findStorageKeys(userId)).thenReturn(List.of("photos/front.jpg"));
        when(storageContributor.storageKeys(userId)).thenReturn(List.of("tryon/result.jpg"));
        TransactionSynchronizationManager.initSynchronization();

        accountService.deleteAccount(userId, "secret");
        TransactionSynchronizationManager.getSynchronizations().forEach(synchronization ->
                synchronization.afterCompletion(TransactionSynchronization.STATUS_ROLLED_BACK));

        verifyNoInteractions(storageService);
    }
}
