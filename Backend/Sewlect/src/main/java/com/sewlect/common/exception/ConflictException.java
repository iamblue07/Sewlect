package com.sewlect.common.exception;

import org.springframework.http.HttpStatus;

public class ConflictException extends AppException {
    public ConflictException(String message) {
        super(message, HttpStatus.CONFLICT);
    }

    public static ConflictException conversationClosed() {
        return new ConflictException("The conversation is no longer open");
    }

    public static ConflictException emailTaken() {
        return new ConflictException("An account with this email already exists");
    }
}
