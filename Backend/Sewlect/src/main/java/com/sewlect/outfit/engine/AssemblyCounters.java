package com.sewlect.outfit.engine;

final class AssemblyCounters {

    private int attempts;
    private int ruleFailures;
    private int differenceFailures;
    private int emptySlotQueries;

    void attempt() {
        attempts++;
    }

    void ruleFailure() {
        ruleFailures++;
    }

    void differenceFailure() {
        differenceFailures++;
    }

    void emptySlotQuery() {
        emptySlotQueries++;
    }

    AssemblyStats stats() {
        return new AssemblyStats(attempts, ruleFailures, differenceFailures, emptySlotQueries);
    }
}
