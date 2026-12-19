package com.sewlect.identity.dto;

import com.sewlect.identity.enums.ClearableProfileField;
import com.sewlect.identity.enums.Sex;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Past;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

public record UserProfileUpdateRequest(

        @Size(min = 1, max = 40)
        String displayName,

        @Past
        LocalDate birthDate,

        Sex sex,

        @DecimalMin(value = "0", inclusive = false)
        @DecimalMax(value = "300")
        BigDecimal heightCm,

        @DecimalMin(value = "0", inclusive = false)
        @DecimalMax(value = "500")
        BigDecimal weightKg,

        @DecimalMin(value = "0", inclusive = false)
        @DecimalMax(value = "50")
        BigDecimal footLengthCm,

        @PositiveOrZero
        @Digits(integer = 8, fraction = 2)
        BigDecimal averageBudgetPerOutfit,

        @Pattern(regexp = "[A-Z]{3}", message = "must be a three-letter ISO 4217 code such as EUR")
        String currency,

        @Schema(description = "Whether the feed follows the current season; null leaves it unchanged. A change "
                + "clears the unseen feed")
        @Nullable Boolean matchCurrentSeason,

        @Schema(description = "Fields to remove. A field can't be both cleared and set.")
        @Nullable List<ClearableProfileField> clear
) {

    public UserProfileUpdateRequest {
        displayName = displayName == null ? null : displayName.strip();
    }
}
