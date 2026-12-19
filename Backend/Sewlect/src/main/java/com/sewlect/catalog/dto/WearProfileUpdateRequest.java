package com.sewlect.catalog.dto;

import com.sewlect.catalog.enums.WearAttribute;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;

import java.util.Map;

public record WearProfileUpdateRequest(
        @Schema(description = "Only the attributes sent change; each is stored as MANUAL and no job overwrites it")
        @NotEmpty Map<WearAttribute, @NotBlank String> facts
) {
}
