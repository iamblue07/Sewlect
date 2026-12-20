package com.sewlect.identity.service;

import com.sewlect.common.exception.BadRequestException;
import com.sewlect.common.storage.service.StorageService;
import com.sewlect.identity.dto.AvatarResponse;
import com.sewlect.identity.dto.PresignedUploadResponse;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.repository.UserProfileRepository;
import com.sewlect.identity.support.IdentityResponseMapper;
import com.sewlect.identity.support.JpegUploadFlow;
import com.sewlect.support.R2TestProperties;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.net.URI;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AvatarServiceTest {

    private static final Instant NOW = Instant.parse("2026-12-06T10:00:00Z");

    @Mock
    private UserProfileRepository userProfileRepository;

    @Mock
    private StorageService storageService;

    private AvatarService avatarService;
    private UUID userId;
    private String key;

    @BeforeEach
    void setUp() {
        avatarService = new AvatarService(userProfileRepository, storageService,
                new JpegUploadFlow(storageService, R2TestProperties.create(), Clock.fixed(NOW, ZoneOffset.UTC)),
                Clock.fixed(NOW, ZoneOffset.UTC),
                new IdentityResponseMapper(storageService, R2TestProperties.create()));
        userId = UUID.randomUUID();
        key = "avatars/" + userId + ".jpg";
    }

    @AfterEach
    void tearDown() {
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.clearSynchronization();
        }
    }

    @Test
    void generateUploadUrl_signsTheDeterministicJpegKey() {
        when(storageService.generateUploadUrl(key, "image/jpeg", R2TestProperties.URL_TTL))
                .thenReturn(URI.create("https://r2.test/upload"));

        PresignedUploadResponse response = avatarService.generateUploadUrl(userId);

        assertThat(response.uploadUrl()).isEqualTo("https://r2.test/upload");
        assertThat(response.expiresAt()).isEqualTo(NOW.plus(R2TestProperties.URL_TTL));
    }

    @Test
    void confirmUpload_withoutAnUploadedObject_returns400() {
        when(storageService.exists(key)).thenReturn(false);

        assertThatThrownBy(() -> avatarService.confirmUpload(userId))
                .isInstanceOf(BadRequestException.class)
                .hasMessage("No profile picture upload found");
        verify(userProfileRepository, never()).findById(any());
    }

    @Test
    void confirmUpload_storesTheKeyAndTimestamp() {
        UserProfile profile = UserProfile.builder().userId(userId).build();
        when(storageService.exists(key)).thenReturn(true);
        when(userProfileRepository.findById(userId)).thenReturn(Optional.of(profile));
        when(storageService.generateDownloadUrl(key, R2TestProperties.URL_TTL))
                .thenReturn(URI.create("https://r2.test/avatar"));

        AvatarResponse response = avatarService.confirmUpload(userId);

        assertThat(profile.getAvatarStorageKey()).isEqualTo(key);
        assertThat(profile.getAvatarUpdatedAt()).isEqualTo(LocalDateTime.ofInstant(NOW, ZoneOffset.UTC));
        assertThat(response.url()).isEqualTo("https://r2.test/avatar");
        assertThat(response.updatedAt()).isEqualTo(NOW);
    }

    @Test
    void delete_clearsTheProfileAndDeletesTheObjectAfterCommit() {
        UserProfile profile = UserProfile.builder().userId(userId)
                .avatarStorageKey(key).avatarUpdatedAt(LocalDateTime.ofInstant(NOW, ZoneOffset.UTC)).build();
        when(userProfileRepository.findById(userId)).thenReturn(Optional.of(profile));
        TransactionSynchronizationManager.initSynchronization();

        avatarService.delete(userId);

        assertThat(profile.getAvatarStorageKey()).isNull();
        assertThat(profile.getAvatarUpdatedAt()).isNull();
        verify(storageService, never()).delete(anyString());
        TransactionSynchronizationManager.getSynchronizations().forEach(TransactionSynchronization::afterCommit);
        verify(storageService).delete(key);
    }

    @Test
    void delete_withoutAStoredAvatarStillDeletesTheKeyAndSurvivesAStorageFailure() {
        UserProfile profile = UserProfile.builder().userId(userId).build();
        when(userProfileRepository.findById(userId)).thenReturn(Optional.of(profile));
        when(storageService.delete(key)).thenThrow(new IllegalStateException("R2 down"));
        TransactionSynchronizationManager.initSynchronization();

        avatarService.delete(userId);
        TransactionSynchronizationManager.getSynchronizations().forEach(TransactionSynchronization::afterCommit);

        verify(storageService).delete(eq(key));
    }

    @Test
    void findAvatar_withoutAKey_isEmpty() {
        assertThat(avatarService.findAvatar(UserProfile.builder().userId(userId).build())).isEmpty();
    }

    @Test
    void findAvatar_withAKey_signsADownloadUrl() {
        UserProfile profile = UserProfile.builder().userId(userId)
                .avatarStorageKey(key).avatarUpdatedAt(LocalDateTime.ofInstant(NOW, ZoneOffset.UTC)).build();
        when(storageService.generateDownloadUrl(key, R2TestProperties.URL_TTL))
                .thenReturn(URI.create("https://r2.test/avatar"));

        assertThat(avatarService.findAvatar(profile)).get()
                .extracting(AvatarResponse::url).isEqualTo("https://r2.test/avatar");
    }
}
