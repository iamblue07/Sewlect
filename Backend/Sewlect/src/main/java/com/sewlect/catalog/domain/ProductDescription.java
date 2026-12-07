package com.sewlect.catalog.domain;

import java.util.UUID;

public record ProductDescription(
        UUID id,
        String description
) {
}
