package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.AuditRunSettings;
import com.sewlect.catalog.domain.AuditSuggestion;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditVerdict;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;

class AuditVerdictResolverTest {

    private final AuditVerdictResolver resolver = new AuditVerdictResolver();
    private final AuditRunSettings settings = new AuditRunSettings("nace-ai/drex-max-v2",
            Map.of(AuditCheck.NAME, 0.3), Map.of());

    @Test
    void lowSingleItem_suggestsRetireEvenWithAFix() {
        AuditVerdict verdict = resolver.resolve(Map.of(AuditCheck.SINGLE_ITEM, 0.2),
                List.of(AuditCheck.SINGLE_ITEM), List.of(suggestion("Shirts", "Tshirts")), settings);

        assertThat(verdict).isEqualTo(AuditVerdict.RETIRE);
    }

    @Test
    void aChoiceDifferingFromTheCurrentValue_isAFix() {
        AuditVerdict verdict = resolver.resolve(Map.of(AuditCheck.SINGLE_ITEM, 0.9, AuditCheck.ARTICLE_TYPE, 0.1),
                List.of(AuditCheck.ARTICLE_TYPE), List.of(suggestion("Shirts", "Tshirts")), settings);

        assertThat(verdict).isEqualTo(AuditVerdict.FIX);
    }

    @Test
    void lowCheckButPassTwoKeptTheCurrentValue_isReview() {
        AuditVerdict verdict = resolver.resolve(Map.of(AuditCheck.SINGLE_ITEM, 0.9, AuditCheck.ARTICLE_TYPE, 0.1),
                List.of(AuditCheck.ARTICLE_TYPE), List.of(suggestion("Shirts", "Shirts")), settings);

        assertThat(verdict).isEqualTo(AuditVerdict.REVIEW);
    }

    @Test
    void onlyTheNameIsLow_isReview() {
        AuditVerdict verdict = resolver.resolve(Map.of(AuditCheck.SINGLE_ITEM, 0.9, AuditCheck.NAME, 0.1),
                List.of(AuditCheck.NAME), List.of(), settings);

        assertThat(verdict).isEqualTo(AuditVerdict.REVIEW);
    }

    @Test
    void nothingLow_isOk() {
        AuditVerdict verdict = resolver.resolve(Map.of(AuditCheck.SINGLE_ITEM, 0.9, AuditCheck.NAME, 0.8),
                List.of(), List.of(), settings);

        assertThat(verdict).isEqualTo(AuditVerdict.OK);
    }

    @Test
    void isLow_usesThePerCheckThresholdAndTheDefaultOtherwise() {
        Map<AuditCheck, Double> scores = Map.of(AuditCheck.NAME, 0.4, AuditCheck.GENDER, 0.4);

        assertThat(resolver.isLow(scores, AuditCheck.NAME, settings)).isFalse();
        assertThat(resolver.isLow(scores, AuditCheck.GENDER, settings)).isTrue();
        assertThat(resolver.isLow(scores, AuditCheck.USAGE, settings)).isFalse();
    }

    @Test
    void isLow_withAStoredThresholdMap_matchesTheSettingsRule() {
        Map<AuditCheck, Double> scores = Map.of(AuditCheck.USAGE, 0.6, AuditCheck.NAME, 0.4, AuditCheck.GENDER, 0.5);
        Map<AuditCheck, Double> stored = Map.of(AuditCheck.USAGE, 0.9);

        assertThat(resolver.isLow(scores, stored, AuditCheck.USAGE)).isTrue();
        assertThat(resolver.isLow(scores, stored, AuditCheck.NAME)).isTrue();
        assertThat(resolver.isLow(scores, stored, AuditCheck.GENDER)).isFalse();
        assertThat(resolver.isLow(scores, stored, AuditCheck.BASE_COLOUR)).isFalse();
    }

    @Test
    void score_isTheLowestPassOneProbability() {
        BigDecimal score = resolver.score(Map.of(AuditCheck.SINGLE_ITEM, 0.97, AuditCheck.BASE_COLOUR, 0.123456));

        assertThat(score).isEqualByComparingTo("0.1235");
    }

    private AuditSuggestion suggestion(String current, String suggested) {
        return new AuditSuggestion(AuditAttribute.ARTICLE_TYPE, current, suggested, 0.9, 0.05, List.of());
    }
}
