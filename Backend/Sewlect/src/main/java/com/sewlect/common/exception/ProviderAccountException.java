package com.sewlect.common.exception;

import java.util.Set;

public class ProviderAccountException extends ExternalServiceException {

    public static final Set<Integer> ACCOUNT_STATUSES = Set.of(401, 402, 403);

    private final String provider;
    private final int status;
    private final String reason;

    public ProviderAccountException(String provider, int status, String reason) {
        super(provider + " refused the call (" + status + "): " + reason
                + ". Fix the account, then resume the job.");
        this.provider = provider;
        this.status = status;
        this.reason = reason;
    }

    public static boolean isAccountStatus(int status) {
        return ACCOUNT_STATUSES.contains(status);
    }

    public String getProvider() {
        return provider;
    }

    public int getStatusCode() {
        return status;
    }

    public String getReason() {
        return reason;
    }
}
