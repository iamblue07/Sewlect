package com.sewlect.common.job.enums;

public enum JobUnavailableReason {
    PROVIDER_NOT_CONFIGURED("its AI provider is not configured: set DEEPINFRA_API_KEY");

    private final String description;

    JobUnavailableReason(String description) {
        this.description = description;
    }

    public String description() {
        return description;
    }
}
