package com.sewlect.admin.dto;

import com.sewlect.identity.enums.Role;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotNull;

public record ChangeUserRoleRequest(
        @Schema(description = "USER or PREMIUM; ADMIN is refused with 400")
        @NotNull Role role
) {
}
