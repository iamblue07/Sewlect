package com.sewlect.admin.dto;

import com.sewlect.identity.enums.Role;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record AdminUserResponse(
        UUID id,
        String email,
        @Nullable String displayName,
        Role role,
        Instant createdAt,
        long completedTryons,
        boolean freeTryonUsed
) {
}
