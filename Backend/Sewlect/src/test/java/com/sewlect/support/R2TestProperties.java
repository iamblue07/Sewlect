package com.sewlect.support;

import com.sewlect.common.storage.properties.R2Properties;

import java.time.Duration;

public final class R2TestProperties {

    public static final Duration URL_TTL = Duration.ofMinutes(15);

    private R2TestProperties() {
    }

    public static R2Properties create() {
        return new R2Properties("https://example.r2.cloudflarestorage.com", "access-key", "secret-key", "test-bucket",
                new R2Properties.Retry(3, Duration.ofMillis(200)), URL_TTL, URL_TTL);
    }
}
