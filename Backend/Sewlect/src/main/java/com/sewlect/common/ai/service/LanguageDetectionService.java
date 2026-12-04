package com.sewlect.common.ai.service;

import com.github.pemistahl.lingua.api.IsoCode639_1;
import com.github.pemistahl.lingua.api.Language;
import com.github.pemistahl.lingua.api.LanguageDetector;
import com.github.pemistahl.lingua.api.LanguageDetectorBuilder;
import com.sewlect.common.ai.properties.LanguageDetectionProperties;
import org.jspecify.annotations.Nullable;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.util.Locale;
import java.util.Optional;

@Service
@EnableConfigurationProperties(LanguageDetectionProperties.class)
public class LanguageDetectionService {

    private final LanguageDetector detector;
    private final int minimumLetters;

    public LanguageDetectionService(LanguageDetectionProperties properties) {
        IsoCode639_1[] languages = properties.supportedLanguages().stream()
                .map(code -> IsoCode639_1.valueOf(code.strip().toUpperCase(Locale.ROOT)))
                .toArray(IsoCode639_1[]::new);
        this.detector = LanguageDetectorBuilder.fromIsoCodes639_1(languages)
                .withMinimumRelativeDistance(properties.minimumRelativeDistance())
                .withPreloadedLanguageModels()
                .build();
        this.minimumLetters = properties.minimumLetters();
    }

    public Optional<Locale> detect(@Nullable String text) {
        if (text == null || countLetters(text) < minimumLetters) {
            return Optional.empty();
        }
        Language language = detector.detectLanguageOf(text);
        if (language == Language.UNKNOWN) {
            return Optional.empty();
        }
        return Optional.of(Locale.forLanguageTag(language.getIsoCode639_1().name().toLowerCase(Locale.ROOT)));
    }

    public boolean isConfidentlyNot(@Nullable String text, Locale expected) {
        return detect(text)
                .map(detected -> !detected.getLanguage().equals(expected.getLanguage()))
                .orElse(false);
    }

    private long countLetters(String text) {
        return text.codePoints().filter(Character::isLetter).count();
    }
}
