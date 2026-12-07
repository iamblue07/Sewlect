package com.sewlect.identity.dto;

import com.sewlect.identity.domain.OnboardingState;
import com.sewlect.identity.enums.Role;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record AccountResponse(
        UUID id,
        String email,
        Role role,
        @Nullable String displayName,
        Instant createdAt,
        OnboardingState onboarding,
        @Nullable AvatarResponse avatar
) {
}
