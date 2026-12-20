package com.sewlect.common.exception;

import org.springframework.http.HttpStatus;

public class RateLimitExceededException extends AppException {

    public RateLimitExceededException(String message) {
        super(message, HttpStatus.TOO_MANY_REQUESTS);
    }

    public static RateLimitExceededException generic() {
        return new RateLimitExceededException("Rate limit exceeded for this operation - try again later");
    }
}