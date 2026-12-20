package com.sewlect.identity.support;

import com.sewlect.common.exception.BadRequestException;
import com.sewlect.common.storage.properties.R2Properties;
import com.sewlect.common.storage.service.StorageService;
import com.sewlect.common.time.support.UtcInstants;
import com.sewlect.identity.dto.PresignedUploadResponse;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;

import java.net.URI;
import java.time.Clock;
import java.time.LocalDateTime;

@Component
@AllArgsConstructor
public class JpegUploadFlow {

    private static final String CONTENT_TYPE = "image/jpeg";

    private final StorageService storageService;
    private final R2Properties r2Properties;
    private final Clock clock;

    public PresignedUploadResponse issueUploadUrl(String storageKey) {
        URI uploadUrl = storageService.generateUploadUrl(storageKey, CONTENT_TYPE, r2Properties.uploadUrlTtl());
        LocalDateTime expiresAt = LocalDateTime.now(clock).plus(r2Properties.uploadUrlTtl());
        return new PresignedUploadResponse(uploadUrl.toString(), UtcInstants.fromUtc(expiresAt));
    }

    public void requireUploaded(String storageKey, String missingMessage) {
        if (!storageService.exists(storageKey)) {
            throw new BadRequestException(missingMessage);
        }
    }
}
