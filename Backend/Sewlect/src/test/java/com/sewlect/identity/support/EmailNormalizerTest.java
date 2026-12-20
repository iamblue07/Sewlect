package com.sewlect.identity.support;

import org.junit.jupiter.api.Test;

import java.util.Locale;

import static org.assertj.core.api.Assertions.assertThat;

class EmailNormalizerTest {

    @Test
    void normalize_trimsAndLowerCases() {
        assertThat(EmailNormalizer.normalize("  Ana.Pop@Example.COM ")).isEqualTo("ana.pop@example.com");
    }

    @Test
    void normalize_underATurkishDefaultLocale_keepsTheDottedI() {
        Locale previous = Locale.getDefault();
        Locale.setDefault(Locale.forLanguageTag("tr-TR"));
        try {
            assertThat(EmailNormalizer.normalize("IRINA@EXAMPLE.COM")).isEqualTo("irina@example.com");
        } finally {
            Locale.setDefault(previous);
        }
    }
}
