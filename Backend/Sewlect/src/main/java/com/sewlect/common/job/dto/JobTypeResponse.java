package com.sewlect.common.job.dto;

import java.util.List;

public record JobTypeResponse(
        String type,
        String labelKey,
        String conflictGroup,
        List<String> parameters
) {
}
