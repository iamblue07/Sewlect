package com.sewlect.common.exception;

import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.Map;

public class FieldValidationException extends BadRequestException {

    public static final String MESSAGE = "Request validation failed";

    private final Map<String, String> fieldErrors;

    public FieldValidationException(Map<String, String> fieldErrors) {
        super(MESSAGE);
        this.fieldErrors = Collections.unmodifiableMap(new LinkedHashMap<>(fieldErrors));
    }

    public Map<String, String> getFieldErrors() {
        return fieldErrors;
    }
}
