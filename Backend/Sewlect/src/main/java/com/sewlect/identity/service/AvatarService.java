package com.sewlect.identity.service;

import com.sewlect.common.exception.BadRequestException;
import com.sewlect.common.storage.service.StorageService;
import com.sewlect.common.storage.util.StorageKeys;
import com.sewlect.common.time.util.UtcInstants;
import com.sewlect.identity.dto.AvatarResponse;
import com.sewlect.identity.dto.PresignedUploadResponse;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.repository.UserProfileRepository;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.net.URI;
import java.time.Clock;
import java.time.LocalDateTime;
import java.util.Optional;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor
public class AvatarService {

    private static final String AVATAR_CONTENT_TYPE = "image/jpeg";

    private final UserProfileRepository userProfileRepository;
    private final StorageService storageService;
    private final Clock clock;

    public PresignedUploadResponse generateUploadUrl(UUID userId) {
        URI uploadUrl = storageService.generateUploadUrl(StorageKeys.avatarKey(userId), AVATAR_CONTENT_TYPE,
                StorageService.DEFAULT_TTL);
        LocalDateTime expiresAt = LocalDateTime.now(clock).plus(StorageService.DEFAULT_TTL);
        return new PresignedUploadResponse(uploadUrl.toString(), UtcInstants.fromUtc(expiresAt));
    }

    @Transactional
    public AvatarResponse confirmUpload(UUID userId) {
        String key = StorageKeys.avatarKey(userId);
        if (!storageService.exists(key)) {
            throw new BadRequestException("No profile picture upload found");
        }
        UserProfile profile = loadProfile(userId);
        profile.setAvatarStorageKey(key);
        profile.setAvatarUpdatedAt(LocalDateTime.now(clock));
        return toResponse(key, profile.getAvatarUpdatedAt());
    }

    @Transactional
    public void delete(UUID userId) {
        UserProfile profile = loadProfile(userId);
        profile.setAvatarStorageKey(null);
        profile.setAvatarUpdatedAt(null);
        String key = StorageKeys.avatarKey(userId);
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                deleteObject(userId, key);
            }
        });
    }

    public Optional<AvatarResponse> findAvatar(UserProfile profile) {
        if (profile.getAvatarStorageKey() == null || profile.getAvatarUpdatedAt() == null) {
            return Optional.empty();
        }
        return Optional.of(toResponse(profile.getAvatarStorageKey(), profile.getAvatarUpdatedAt()));
    }

    private void deleteObject(UUID userId, String key) {
        try {
            storageService.delete(key);
        } catch (RuntimeException e) {
            log.warn("Failed to delete the profile picture of user {}", userId, e);
        }
    }

    private AvatarResponse toResponse(String key, LocalDateTime updatedAt) {
        URI downloadUrl = storageService.generateDownloadUrl(key, StorageService.DEFAULT_TTL);
        return new AvatarResponse(downloadUrl.toString(), UtcInstants.fromUtc(updatedAt));
    }

    private UserProfile loadProfile(UUID userId) {
        return userProfileRepository.findById(userId)
                .orElseThrow(() -> new IllegalStateException("Authenticated user has no profile row: " + userId));
    }
}
