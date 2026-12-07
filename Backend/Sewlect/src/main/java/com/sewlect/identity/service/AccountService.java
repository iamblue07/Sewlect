package com.sewlect.identity.service;

import com.sewlect.common.time.util.UtcInstants;
import com.sewlect.common.exception.BadRequestException;
import com.sewlect.common.exception.RateLimitExceededException;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.common.ratelimit.RateLimiter;
import com.sewlect.common.storage.service.StorageService;
import com.sewlect.common.storage.util.StorageKeys;
import com.sewlect.identity.domain.OnboardingState;
import com.sewlect.identity.dto.AccountResponse;
import com.sewlect.identity.entity.User;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.enums.PhotoType;
import com.sewlect.identity.properties.PasswordChangeProperties;
import com.sewlect.identity.repository.UserProfileRepository;
import com.sewlect.identity.repository.UserRepository;
import com.sewlect.identity.repository.UserStylePreferenceRepository;
import com.sewlect.tryon.service.TryonStorageQueryService;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor
public class AccountService {

    private final UserRepository userRepository;
    private final UserProfileRepository userProfileRepository;
    private final UserStylePreferenceRepository userStylePreferenceRepository;
    private final PhotoService photoService;
    private final AvatarService avatarService;
    private final TryonStorageQueryService tryonStorageQueryService;
    private final StorageService storageService;
    private final PasswordEncoder passwordEncoder;
    private final RateLimiter rateLimiter;
    private final PasswordChangeProperties passwordChangeProperties;
    private final SecurityEventLogger securityEventLogger;

    @Transactional(readOnly = true)
    public AccountResponse getAccount(UUID userId) {
        User user = loadUser(userId);
        UserProfile profile = userProfileRepository.findById(userId)
                .orElseThrow(() -> new IllegalStateException("Authenticated user has no profile row: " + userId));

        OnboardingState onboarding = new OnboardingState(
                profile.getSex() != null,
                userStylePreferenceRepository.existsByUserId(userId),
                photoService.hasPhoto(userId, PhotoType.FRONT));

        return new AccountResponse(user.getId(), user.getEmail(), user.getRole(), profile.getDisplayName(),
                UtcInstants.fromUtc(user.getCreatedAt()), onboarding, avatarService.findAvatar(profile).orElse(null));
    }

    @Transactional
    public void deleteAccount(UUID userId, String password) {
        if (!rateLimiter.tryConsume(userId.toString(), AuthService.PASSWORD_CHANGE_OPERATION_KEY,
                passwordChangeProperties.rateLimit(), passwordChangeProperties.window())) {
            throw new RateLimitExceededException("Too many password attempts - try again later");
        }

        User user = loadUser(userId);
        if (!passwordEncoder.matches(password, user.getPasswordHash())) {
            throw new BadRequestException("The password is incorrect");
        }

        List<String> storageKeys = new ArrayList<>(photoService.findStorageKeys(userId));
        storageKeys.addAll(tryonStorageQueryService.findResultKeys(userId));
        storageKeys.add(StorageKeys.avatarKey(userId));

        userRepository.delete(user);

        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                securityEventLogger.accountDeleted(userId);
                deleteStoredObjects(userId, storageKeys);
            }
        });
    }

    private void deleteStoredObjects(UUID userId, List<String> storageKeys) {
        for (String key : storageKeys) {
            try {
                storageService.delete(key);
            } catch (RuntimeException e) {
                log.warn("Failed to delete stored object {} of deleted user {}", key, userId, e);
            }
        }
    }

    private User loadUser(UUID userId) {
        return userRepository.findById(userId)
                .orElseThrow(() -> new IllegalStateException("Authenticated user vanished: " + userId));
    }
}
