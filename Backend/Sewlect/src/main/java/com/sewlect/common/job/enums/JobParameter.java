package com.sewlect.common.job.enums;

public enum JobParameter {
    LIMIT("limit"),
    MODEL("model"),
    THRESHOLDS("thresholds"),
    MIN_CONFIDENCE("minConfidence"),
    REAUDIT("reaudit"),
    MAX_SCORE("maxScore");

    private final String fieldName;

    JobParameter(String fieldName) {
        this.fieldName = fieldName;
    }

    public String fieldName() {
        return fieldName;
    }
}
