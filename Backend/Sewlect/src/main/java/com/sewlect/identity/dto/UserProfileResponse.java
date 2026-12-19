package com.sewlect.identity.dto;

import com.sewlect.identity.enums.Sex;
import io.swagger.v3.oas.annotations.media.Schema;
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
        List<StyleTagResponse> styleTags,
        @Schema(description = "Whether the feed follows the current season (Northern hemisphere)")
        boolean matchCurrentSeason,
        @Schema(description = "Set only on PUT: true when this update changed matchCurrentSeason or the budget and the unseen "
                + "feed was cleared, so the app should reload the feed; false when nothing was cleared")
        @Nullable Boolean feedCleared
) {
}
