package com.sewlect.share.properties;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.context.properties.bind.DefaultValue;
import org.springframework.validation.annotation.Validated;

import java.time.Duration;
import java.util.List;

@Validated
@ConfigurationProperties(prefix = "share")
public record ShareProperties(
        @DefaultValue("") @NotNull String baseUrl,
        @DefaultValue("") @NotNull String storeUrl,
        @DefaultValue Android android,
        @NotNull Duration assetMaxAge,
        @NotNull Duration outfitPageMaxAge,
        @Positive int descriptionLimit
) {

    public record Android(
            @DefaultValue("com.sewlect.app") String packageName,
            @DefaultValue List<String> sha256Fingerprints
    ) {
    }
}
