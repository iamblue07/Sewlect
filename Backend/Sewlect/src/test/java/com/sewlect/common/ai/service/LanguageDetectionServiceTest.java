package com.sewlect.common.ai.service;

import com.sewlect.support.LanguageDetectors;
import org.junit.jupiter.api.Test;

import java.util.Locale;

import static org.assertj.core.api.Assertions.assertThat;

class LanguageDetectionServiceTest {

    private final LanguageDetectionService detector = LanguageDetectors.production();

    @Test
    void detect_englishSentence_isEnglish() {
        assertThat(detector.detect("I need a relaxed outfit for a summer wedding in the countryside"))
                .contains(Locale.ENGLISH);
    }

    @Test
    void detect_germanSentence_isGerman() {
        assertThat(detector.detect("Ich brauche ein entspanntes Outfit für eine Hochzeit im Sommer auf dem Land"))
                .contains(Locale.GERMAN);
    }

    @Test
    void detect_romanianSentence_isRomanian() {
        assertThat(detector.detect("Am nevoie de o ținută relaxată pentru o nuntă de vară la țară"))
                .map(Locale::getLanguage)
                .contains("ro");
    }

    @Test
    void detect_textShorterThanTheLetterMinimum_isEmpty() {
        assertThat(detector.detect("ja, blau")).isEmpty();
        assertThat(detector.detect("hello")).isEmpty();
    }

    @Test
    void detect_ambiguousText_isEmpty() {
        assertThat(detector.detect("Outfit Jeans Sneakers Blazer")).isEmpty();
    }

    @Test
    void detect_nullOrLettersOnlyInNumbers_isEmpty() {
        assertThat(detector.detect(null)).isEmpty();
        assertThat(detector.detect("1234567890 !!! 42 99")).isEmpty();
    }

    @Test
    void isConfidentlyNot_unknownLanguage_isFalse() {
        assertThat(detector.isConfidentlyNot("ok", Locale.ENGLISH)).isFalse();
    }

    @Test
    void isConfidentlyNot_germanAgainstEnglish_isTrue() {
        assertThat(detector.isConfidentlyNot(
                "ein leichtes Kleid mit flachen Schuhen für eine Hochzeit im Sommer", Locale.ENGLISH)).isTrue();
    }

    @Test
    void isConfidentlyNot_englishAgainstEnglish_isFalse() {
        assertThat(detector.isConfidentlyNot("a light pastel dress with flat shoes for a summer wedding",
                Locale.ENGLISH)).isFalse();
    }
}
