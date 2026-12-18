package com.sewlect.common.job.enums;

public enum JobParameter {
    LIMIT("limit"),
    MODEL("model"),
    THRESHOLDS("thresholds"),
    MIN_CONFIDENCE("minConfidence"),
    REAUDIT("reaudit"),
    MAX_SCORE("maxScore"),
    DRY_RUN("dryRun"),
    REPROFILE("reprofile");

    private final String fieldName;

    JobParameter(String fieldName) {
        this.fieldName = fieldName;
    }

    public String fieldName() {
        return fieldName;
    }
}
