package com.sewlect.share.properties;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.context.properties.bind.DefaultValue;

import java.util.List;

@ConfigurationProperties(prefix = "share")
public record ShareProperties(
        @DefaultValue("") String baseUrl,
        @DefaultValue("") String storeUrl,
        @DefaultValue Android android
) {

    public record Android(
            @DefaultValue("com.sewlect.app") String packageName,
            @DefaultValue List<String> sha256Fingerprints
    ) {
    }
}
