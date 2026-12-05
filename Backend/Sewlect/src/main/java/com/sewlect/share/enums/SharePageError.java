package com.sewlect.share.enums;

import lombok.AllArgsConstructor;
import lombok.Getter;
import org.springframework.http.HttpStatus;

@Getter
@AllArgsConstructor
public enum SharePageError {

    NOT_FOUND(HttpStatus.NOT_FOUND, "This outfit isn't available", "The link may be old or mistyped.", true),
    TOO_MANY_REQUESTS(HttpStatus.TOO_MANY_REQUESTS, "Hold on a moment", "Too many requests. Try again in a minute.",
            false),
    UNEXPECTED(HttpStatus.INTERNAL_SERVER_ERROR, "Something went wrong", "Try again in a little while.", false);

    private final HttpStatus status;
    private final String heading;
    private final String message;
    private final boolean offersApp;
}
