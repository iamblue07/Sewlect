package com.sewlect.admin.properties;

import com.sewlect.common.persistence.support.PageLimits;
import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "admin.users")
public record AdminUserProperties(
        @Positive int defaultPageSize,
        @Positive int maxPageSize
) {

    public PageLimits pageLimits() {
        return new PageLimits(defaultPageSize, maxPageSize);
    }
}
