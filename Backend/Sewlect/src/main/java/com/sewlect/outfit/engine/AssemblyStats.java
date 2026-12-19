package com.sewlect.outfit.engine;

public record AssemblyStats(
        int attempts,
        int ruleFailures,
        int differenceFailures,
        int emptySlotQueries
) {

    public AssemblyStats plus(AssemblyStats other) {
        return new AssemblyStats(attempts + other.attempts, ruleFailures + other.ruleFailures,
                differenceFailures + other.differenceFailures, emptySlotQueries + other.emptySlotQueries);
    }
}
