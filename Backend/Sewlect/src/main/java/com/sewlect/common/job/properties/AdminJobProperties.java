package com.sewlect.common.job.properties;

import com.sewlect.common.persistence.support.PageLimits;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

import java.time.Duration;

@Validated
@ConfigurationProperties(prefix = "common.job")
public record AdminJobProperties(
        @NotNull Duration staleAfter,
        @NotNull Duration heartbeatInterval,
        @Min(1) int corePoolSize,
        @Min(1) int maxPoolSize,
        @Min(0) int queueCapacity,
        @Min(1) int defaultPageSize,
        @Min(1) int maxPageSize,
        @Min(1) int progressEvery
) {

    public PageLimits pageLimits() {
        return new PageLimits(defaultPageSize, maxPageSize);
    }
}
