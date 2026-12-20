package com.sewlect.common.exception;

import org.springframework.http.HttpStatus;

public class ServiceUnavailableException extends AppException {

    public ServiceUnavailableException(String message) {
        super(message, HttpStatus.SERVICE_UNAVAILABLE);
    }

    public static ServiceUnavailableException queueFull(String what) {
        return new ServiceUnavailableException("The " + what + " queue is full - try again shortly");
    }
}
