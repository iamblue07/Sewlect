package com.sewlect.common.exception;

import org.springframework.http.HttpStatus;

public class PremiumRequiredException extends AppException {

    public static final String TRYON_MESSAGE =
            "Virtual try-on is a Premium feature, and the free try-on on this account is used";

    public PremiumRequiredException(String message) {
        super(message, HttpStatus.FORBIDDEN);
    }
}
