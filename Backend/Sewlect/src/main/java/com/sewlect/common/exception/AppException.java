package com.sewlect.common.exception;

import org.jspecify.annotations.Nullable;
import org.springframework.http.HttpStatus;

public abstract class AppException extends RuntimeException {

    private final HttpStatus status;
    private final @Nullable String code;

    public AppException(String message, HttpStatus status) {
        this(message, status, null);
    }

    protected AppException(String message, HttpStatus status, @Nullable String code) {
        super(message);
        this.status = status;
        this.code = code;
    }

    public HttpStatus getStatus() {
        return status;
    }

    public @Nullable String getCode() {
        return code;
    }
}
