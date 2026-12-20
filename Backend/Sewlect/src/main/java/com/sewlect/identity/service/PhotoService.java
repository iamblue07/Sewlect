package com.sewlect.identity.service;

import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.common.storage.support.StorageKeys;
import com.sewlect.identity.dto.PresignedUploadResponse;
import com.sewlect.identity.dto.UserPhotoResponse;
import com.sewlect.identity.entity.UserBodyPhoto;
import com.sewlect.identity.enums.PhotoType;
import com.sewlect.identity.repository.UserBodyPhotoRepository;
import com.sewlect.identity.support.IdentityResponseMapper;
import com.sewlect.identity.support.JpegUploadFlow;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import java.util.UUID;

@Service
@AllArgsConstructor
public class PhotoService {

    private final UserBodyPhotoRepository userBodyPhotoRepository;
    private final JpegUploadFlow uploadFlow;
    private final Clock clock;
    private final IdentityResponseMapper responseMapper;

    public PresignedUploadResponse generateUploadUrl(UUID userId, PhotoType photoType) {
        String key = StorageKeys.bodyPhotoKey(userId, photoType.name().toLowerCase(Locale.ROOT));

        return uploadFlow.issueUploadUrl(key);
    }

    @Transactional
    public UserPhotoResponse confirmUpload(UUID userId, PhotoType photoType) {
        String key = StorageKeys.bodyPhotoKey(userId, photoType.name().toLowerCase(Locale.ROOT));

        uploadFlow.requireUploaded(key, "No upload found for photo type: " + photoType);

        userBodyPhotoRepository.upsertUpload(userId, photoType.name(), key, LocalDateTime.now(clock));

        return responseMapper.toPhoto(photoType, key);
    }

    @Transactional(readOnly = true)
    public List<UserPhotoResponse> listPhotos(UUID userId) {
        return userBodyPhotoRepository.findAllByUserId(userId).stream()
                .map(photo -> responseMapper.toPhoto(photo.getPhotoType(), photo.getStorageKey()))
                .toList();
    }

    public String getStorageKey(UUID userId, PhotoType photoType) {
        return userBodyPhotoRepository.findByUserIdAndPhotoType(userId, photoType)
                .map(UserBodyPhoto::getStorageKey)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "No " + photoType.name().toLowerCase(Locale.ROOT) + " body photo found for user " + userId));
    }

    public boolean hasPhoto(UUID userId, PhotoType photoType) {
        return userBodyPhotoRepository.existsByUserIdAndPhotoType(userId, photoType);
    }

    public List<String> findStorageKeys(UUID userId) {
        return userBodyPhotoRepository.findAllByUserId(userId).stream()
                .map(UserBodyPhoto::getStorageKey)
                .toList();
    }

    public Optional<LocalDateTime> getLastModifiedAt(UUID userId, PhotoType photoType) {
        return userBodyPhotoRepository.findByUserIdAndPhotoType(userId, photoType)
                .map(photo -> photo.getUpdatedAt() != null ? photo.getUpdatedAt() : photo.getCreatedAt());
    }


}