package com.sewlect.identity.dto;

import java.time.Instant;

public record PresignedUploadResponse(

        String uploadUrl,

        Instant expiresAt
) {
}
