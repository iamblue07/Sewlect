package com.sewlect.admin.dto;

import jakarta.validation.constraints.NotBlank;

public record SelectModelRequest(
        @NotBlank String model
) {
}
