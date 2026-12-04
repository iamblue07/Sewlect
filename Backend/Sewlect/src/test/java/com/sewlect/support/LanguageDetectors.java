package com.sewlect.support;

import com.sewlect.common.ai.properties.LanguageDetectionProperties;
import com.sewlect.common.ai.service.LanguageDetectionService;

import java.util.List;

public final class LanguageDetectors {

    private static final LanguageDetectionService DETECTOR = new LanguageDetectionService(
            new LanguageDetectionProperties(List.of("en", "de", "fr", "es", "it", "pt", "nl", "ro", "pl"), 0.1, 12));

    private LanguageDetectors() {
    }

    public static LanguageDetectionService production() {
        return DETECTOR;
    }
}
