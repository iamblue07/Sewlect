package com.sewlect.common.job.domain;

import com.sewlect.common.job.enums.JobUnavailableReason;
import org.jspecify.annotations.Nullable;

public record JobAvailability(boolean available, @Nullable JobUnavailableReason reason) {

    public static final JobAvailability AVAILABLE = new JobAvailability(true, null);

    public JobAvailability {
        if (available == (reason != null)) {
            throw new IllegalArgumentException("An available job has no reason; an unavailable one needs one");
        }
    }

    public static JobAvailability unavailable(JobUnavailableReason reason) {
        return new JobAvailability(false, reason);
    }

    public static JobAvailability providerConfigured(boolean configured) {
        return configured ? AVAILABLE : unavailable(JobUnavailableReason.PROVIDER_NOT_CONFIGURED);
    }
}
