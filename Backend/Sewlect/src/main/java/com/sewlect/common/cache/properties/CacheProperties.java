package com.sewlect.common.cache.properties;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "common.cache")
public record CacheProperties(
        boolean enabled
) {
}
