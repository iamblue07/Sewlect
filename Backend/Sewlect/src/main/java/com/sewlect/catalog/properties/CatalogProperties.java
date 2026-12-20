package com.sewlect.catalog.properties;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

import java.util.Currency;
import java.util.Locale;

@Validated
@ConfigurationProperties(prefix = "catalog")
public record CatalogProperties(
        @NotNull @Pattern(regexp = "[A-Z]{3}") String currency
) {

    public String currencySymbol() {
        return Currency.getInstance(currency).getSymbol(Locale.ROOT);
    }
}
