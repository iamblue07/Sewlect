package com.sewlect.common.job.enums;

import java.util.Set;

public enum AdminJobStatus {
    QUEUED,
    RUNNING,
    CANCELLING,
    SUCCEEDED,
    FAILED,
    CANCELLED,
    INTERRUPTED;

    public static final Set<AdminJobStatus> ACTIVE = Set.of(QUEUED, RUNNING, CANCELLING);

    public static final Set<AdminJobStatus> IN_PROGRESS = Set.of(RUNNING, CANCELLING);

    public static final Set<AdminJobStatus> RESUMABLE = Set.of(INTERRUPTED, FAILED);
}
