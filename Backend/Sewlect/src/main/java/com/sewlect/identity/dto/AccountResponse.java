package com.sewlect.identity.dto;

import com.sewlect.identity.domain.OnboardingState;
import com.sewlect.identity.enums.Role;

import java.time.LocalDateTime;
import java.util.UUID;

public record AccountResponse(
        UUID id,
        String email,
        Role role,
        String displayName,
        LocalDateTime createdAt,
        OnboardingState onboarding
) {
}
