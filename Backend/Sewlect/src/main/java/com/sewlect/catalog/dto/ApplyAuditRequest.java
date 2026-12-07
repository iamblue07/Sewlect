package com.sewlect.catalog.dto;

import com.sewlect.catalog.enums.AuditAttribute;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;

import java.util.Map;

public record ApplyAuditRequest(
        @NotEmpty Map<AuditAttribute, @NotBlank String> changes
) {
}
