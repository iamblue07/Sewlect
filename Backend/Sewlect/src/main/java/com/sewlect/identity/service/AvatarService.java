package com.sewlect.identity.service;

import com.sewlect.common.storage.service.StorageService;
import com.sewlect.common.storage.support.StorageKeys;
import com.sewlect.identity.dto.AvatarResponse;
import com.sewlect.identity.dto.PresignedUploadResponse;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.repository.UserProfileRepository;
import com.sewlect.identity.support.IdentityResponseMapper;
import com.sewlect.identity.support.JpegUploadFlow;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.time.Clock;
import java.time.LocalDateTime;
import java.util.Optional;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor
public class AvatarService {

    private final UserProfileRepository userProfileRepository;
    private final StorageService storageService;
    private final JpegUploadFlow uploadFlow;
    private final Clock clock;
    private final IdentityResponseMapper responseMapper;

    public PresignedUploadResponse generateUploadUrl(UUID userId) {
        return uploadFlow.issueUploadUrl(StorageKeys.avatarKey(userId));
    }

    @Transactional
    public AvatarResponse confirmUpload(UUID userId) {
        String key = StorageKeys.avatarKey(userId);
        uploadFlow.requireUploaded(key, "No profile picture upload found");
        UserProfile profile = loadProfile(userId);
        profile.setAvatarStorageKey(key);
        profile.setAvatarUpdatedAt(LocalDateTime.now(clock));
        return responseMapper.toAvatar(key, profile.getAvatarUpdatedAt());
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
        return Optional.of(responseMapper.toAvatar(profile.getAvatarStorageKey(), profile.getAvatarUpdatedAt()));
    }

    private void deleteObject(UUID userId, String key) {
        try {
            storageService.delete(key);
        } catch (RuntimeException e) {
            log.warn("Failed to delete the profile picture of user {}", userId, e);
        }
    }


    private UserProfile loadProfile(UUID userId) {
        return userProfileRepository.findById(userId)
                .orElseThrow(() -> new IllegalStateException("Authenticated user has no profile row: " + userId));
    }
}
