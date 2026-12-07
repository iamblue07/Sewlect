package com.sewlect.identity.dto;

import java.time.Instant;

public record AvatarResponse(
        String url,
        Instant updatedAt
) {
}
