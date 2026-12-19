package com.sewlect.common.job.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Positive;
import org.jspecify.annotations.Nullable;

import java.util.Map;

public record StartJobRequest(
        @NotBlank String type,
        @Nullable @Positive Integer limit,
        @Nullable String model,
        @Nullable Map<String, Double> thresholds,
        @Nullable Double minConfidence,
        @Nullable Boolean reaudit,
        @Nullable Double maxScore,
        @Schema(description = "AUDIT_PIN_REPAIR only: count what would change and write nothing; default false")
        @Nullable Boolean dryRun,
        @Schema(description = "WEAR_PROFILE only: NEW profiles eligible products not yet profiled (the default), "
                + "RULES applies the rules again to profiled products without the judge, "
                + "ALL profiles every eligible product again; manual values are always kept",
                allowableValues = {"NEW", "RULES", "ALL"})
        @Nullable String mode
) {
}
