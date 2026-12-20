package com.sewlect.identity.support;

import com.sewlect.common.storage.properties.R2Properties;
import com.sewlect.common.storage.service.StorageService;
import com.sewlect.common.time.support.UtcInstants;
import com.sewlect.identity.dto.AvatarResponse;
import com.sewlect.identity.dto.UserPhotoResponse;
import com.sewlect.identity.dto.UserProfileResponse;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.enums.PhotoType;
import com.sewlect.identity.dto.StyleTagResponse;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.net.URI;
import java.time.LocalDateTime;
import java.util.List;

@Component
@AllArgsConstructor
public class IdentityResponseMapper {

    private final StorageService storageService;
    private final R2Properties r2Properties;

    public AvatarResponse toAvatar(String key, LocalDateTime updatedAt) {
        return new AvatarResponse(downloadUrl(key), UtcInstants.fromUtc(updatedAt));
    }

    public UserPhotoResponse toPhoto(PhotoType photoType, String storageKey) {
        return new UserPhotoResponse(photoType, downloadUrl(storageKey));
    }

    public UserProfileResponse toProfile(UserProfile profile, List<StyleTagResponse> styleTags,
                                         @Nullable Boolean feedCleared) {
        return new UserProfileResponse(
                profile.getDisplayName(),
                profile.getBirthDate(),
                profile.getSex(),
                profile.getHeightCm(),
                profile.getWeightKg(),
                profile.getFootLengthCm(),
                profile.getAverageBudgetPerOutfit(),
                profile.getCurrency(),
                styleTags,
                profile.isMatchCurrentSeason(),
                feedCleared
        );
    }

    private String downloadUrl(String key) {
        URI downloadUrl = storageService.generateDownloadUrl(key, r2Properties.downloadUrlTtl());
        return downloadUrl.toString();
    }
}
