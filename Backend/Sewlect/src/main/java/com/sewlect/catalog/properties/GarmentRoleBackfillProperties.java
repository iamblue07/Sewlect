package com.sewlect.catalog.properties;

import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "catalog.role-backfill")
public record GarmentRoleBackfillProperties(
        boolean enabled,
        @Positive int pageSize
) {
}
