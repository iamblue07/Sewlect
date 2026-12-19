package com.sewlect.outfit.engine;

public record AssemblyStats(
        int attempts,
        int ruleFailures,
        int differenceFailures,
        int emptySlotQueries
) {
}
