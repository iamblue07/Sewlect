package com.sewlect.common.job.dto;

import com.sewlect.common.job.enums.JobUnavailableReason;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record JobTypeResponse(
        String type,
        String labelKey,
        String conflictGroup,
        List<String> parameters,
        boolean available,
        @Nullable JobUnavailableReason unavailableReason
) {
}
