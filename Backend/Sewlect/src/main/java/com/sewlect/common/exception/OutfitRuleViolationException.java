package com.sewlect.common.exception;

import org.springframework.http.HttpStatus;

public class OutfitRuleViolationException extends AppException {

    public static final String CODE = "OUTFIT_RULE_VIOLATION";
    public static final String MESSAGE = "This piece doesn't go with the rest of the outfit";

    public OutfitRuleViolationException() {
        super(MESSAGE, HttpStatus.UNPROCESSABLE_ENTITY, CODE);
    }
}
