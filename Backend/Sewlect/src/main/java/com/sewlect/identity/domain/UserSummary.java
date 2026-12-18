package com.sewlect.identity.domain;

import com.sewlect.identity.enums.Role;
import org.jspecify.annotations.Nullable;

import java.time.LocalDateTime;
import java.util.UUID;

public record UserSummary(
        UUID id,
        String email,
        @Nullable String displayName,
        Role role,
        LocalDateTime createdAt,
        boolean freeTryonUsed
) {
}
