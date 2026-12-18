package com.sewlect.identity.enums;

public enum Role {
    USER,
    PREMIUM,
    ADMIN;

    public boolean mayRenderTryons() {
        return this == PREMIUM || this == ADMIN;
    }
}
