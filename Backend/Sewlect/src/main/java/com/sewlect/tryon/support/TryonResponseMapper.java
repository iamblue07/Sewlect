package com.sewlect.tryon.support;

import com.sewlect.common.storage.properties.R2Properties;
import com.sewlect.common.storage.service.StorageService;
import com.sewlect.common.time.support.UtcInstants;
import com.sewlect.tryon.dto.TryonStatusResponse;
import com.sewlect.tryon.dto.TryonSummaryResponse;
import com.sewlect.tryon.entity.TryonRequest;
import com.sewlect.tryon.enums.TryonRequestStatus;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.util.UUID;

@Component
@AllArgsConstructor
public class TryonResponseMapper {

    private final StorageService storageService;
    private final R2Properties r2Properties;

    public TryonStatusResponse toStatus(TryonRequest tryonRequest, int totalSteps, int completedSteps,
                                        @Nullable UUID currentProductId) {
        return new TryonStatusResponse(tryonRequest.getId(), tryonRequest.getStatus(), resultImageUrl(tryonRequest),
                tryonRequest.getErrorMessage(), totalSteps, completedSteps, currentProductId);
    }

    public TryonSummaryResponse toSummary(TryonRequest tryonRequest) {
        UUID outfitId = tryonRequest.getOutfit() != null ? tryonRequest.getOutfit().getId() : null;
        return new TryonSummaryResponse(tryonRequest.getId(), outfitId, tryonRequest.getStatus(),
                resultImageUrl(tryonRequest), UtcInstants.fromUtc(tryonRequest.getCreatedAt()),
                UtcInstants.fromUtc(tryonRequest.getCompletedAt()));
    }

    private @Nullable String resultImageUrl(TryonRequest tryonRequest) {
        if (tryonRequest.getStatus() != TryonRequestStatus.COMPLETE) {
            return null;
        }
        return storageService
                .generateDownloadUrl(tryonRequest.getResultImageStorageKey(), r2Properties.downloadUrlTtl())
                .toString();
    }
}
