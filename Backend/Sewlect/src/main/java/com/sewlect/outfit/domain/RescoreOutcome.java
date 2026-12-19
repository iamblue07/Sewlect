package com.sewlect.outfit.domain;

import java.util.List;
import java.util.UUID;

public record RescoreOutcome(
        List<UUID> rescored,
        int skipped
) {

    public RescoreOutcome {
        rescored = List.copyOf(rescored);
    }
}
