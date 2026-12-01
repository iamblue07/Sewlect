package com.sewlect.identity.dto;

import com.sewlect.identity.enums.Sex;
import org.jspecify.annotations.Nullable;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

public record UserProfileResponse(

        @Nullable String displayName,
        @Nullable LocalDate birthDate,
        @Nullable Sex sex,
        @Nullable BigDecimal heightCm,
        @Nullable BigDecimal weightKg,
        @Nullable BigDecimal footLengthCm,
        @Nullable BigDecimal averageBudgetPerOutfit,
        @Nullable String currency,
        List<StyleTagResponse> styleTags
) {
}
