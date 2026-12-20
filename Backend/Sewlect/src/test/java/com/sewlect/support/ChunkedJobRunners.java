package com.sewlect.support;

import com.sewlect.common.job.properties.AdminJobProperties;
import com.sewlect.common.job.support.ChunkedJobRunner;

import java.time.Duration;

public final class ChunkedJobRunners {

    private ChunkedJobRunners() {
    }

    public static ChunkedJobRunner create() {
        return new ChunkedJobRunner(new AdminJobProperties(Duration.ofMinutes(5), Duration.ofSeconds(30), 2, 2, 4,
                20, 100, 50));
    }
}
