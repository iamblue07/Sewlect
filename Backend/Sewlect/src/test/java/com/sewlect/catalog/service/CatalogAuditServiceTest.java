package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.AuditOutcome;
import com.sewlect.catalog.domain.AuditRunSettings;
import com.sewlect.catalog.domain.AuditSuggestion;
import com.sewlect.catalog.domain.AuditedProduct;
import com.sewlect.catalog.domain.VocabularyEntry;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.support.AuditOptionSelector;
import com.sewlect.catalog.support.AuditVerdictResolver;
import com.sewlect.catalog.support.CatalogAuditQuestions;
import com.sewlect.common.ai.domain.JevAnswer;
import com.sewlect.common.ai.domain.JevRequest;
import com.sewlect.common.ai.domain.JevResult;
import com.sewlect.common.ai.domain.JevUsage;
import com.sewlect.common.ai.service.JevClassifierClient;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class CatalogAuditServiceTest {

    private static final String MODEL = "typesafe/jev-1.14.0";

    @Mock
    private JevClassifierClient jevClassifierClient;

    private CatalogAuditService service;
    private AuditRunSettings settings;
    private final AuditedProduct product = new AuditedProduct(UUID.randomUUID(), "A white cotton t-shirt.",
            "White Tee", "Men", "Shirts", "White", "Casual");

    @BeforeEach
    void setUp() {
        service = new CatalogAuditService(jevClassifierClient, new CatalogAuditQuestions(), new AuditOptionSelector(),
                new AuditVerdictResolver());
        settings = new AuditRunSettings(MODEL, Map.of(AuditCheck.ARTICLE_TYPE, 0.6), Map.of(
                AuditAttribute.GENDER, List.of(new VocabularyEntry("Men", 10), new VocabularyEntry("Women", 9)),
                AuditAttribute.ARTICLE_TYPE, List.of(new VocabularyEntry("Tshirts", 10), new VocabularyEntry("Shirts", 8)),
                AuditAttribute.BASE_COLOUR, List.of(new VocabularyEntry("White", 10), new VocabularyEntry("Black", 9)),
                AuditAttribute.USAGE, List.of(new VocabularyEntry("Casual", 10), new VocabularyEntry("Formal", 3))));
    }

    @Test
    void everyCheckPasses_onlyPassOneIsAskedAndTheVerdictIsOk() {
        when(jevClassifierClient.classify(eq(MODEL), any())).thenReturn(pass1(Map.of()));

        AuditOutcome outcome = service.audit(product, settings);

        assertThat(outcome.verdict()).isEqualTo(AuditVerdict.OK);
        assertThat(outcome.suggestions()).isEmpty();
        assertThat(outcome.scores()).hasSize(6);
        assertThat(outcome.inputTokens()).isEqualTo(900);
        verify(jevClassifierClient, times(1)).classify(eq(MODEL), any());
    }

    @Test
    void lowArticleType_asksPassTwoForThatAttributeOnlyAndStoresTheChoice() {
        when(jevClassifierClient.classify(eq(MODEL), any()))
                .thenReturn(pass1(Map.of("article_type", 0.55)))
                .thenReturn(new JevResult("jev-1.14.0", Map.of("article_type", choice("Tshirts", 0.92,
                        Map.of("Tshirts", 0.92, "Shirts", 0.08))), new JevUsage(400, 0)));

        AuditOutcome outcome = service.audit(product, settings);

        ArgumentCaptor<JevRequest> requests = ArgumentCaptor.forClass(JevRequest.class);
        verify(jevClassifierClient, times(2)).classify(eq(MODEL), requests.capture());
        assertThat(requests.getAllValues().get(1).questions()).containsOnlyKeys("article_type");
        assertThat(outcome.verdict()).isEqualTo(AuditVerdict.FIX);
        AuditSuggestion suggestion = outcome.suggestions().getFirst();
        assertThat(suggestion.attribute()).isEqualTo(AuditAttribute.ARTICLE_TYPE);
        assertThat(suggestion.current()).isEqualTo("Shirts");
        assertThat(suggestion.suggested()).isEqualTo("Tshirts");
        assertThat(suggestion.confidence()).isEqualTo(0.92);
        assertThat(suggestion.currentProbability()).isEqualTo(0.08);
        assertThat(suggestion.top()).extracting(option -> option.value()).containsExactly("Tshirts", "Shirts");
        assertThat(outcome.inputTokens()).isEqualTo(1300);
        assertThat(outcome.score()).isEqualByComparingTo("0.5500");
    }

    @Test
    void lowNameOnly_hasNoPassTwoAndIsReview() {
        when(jevClassifierClient.classify(eq(MODEL), any())).thenReturn(pass1(Map.of("name", 0.1)));

        AuditOutcome outcome = service.audit(product, settings);

        assertThat(outcome.verdict()).isEqualTo(AuditVerdict.REVIEW);
        verify(jevClassifierClient, times(1)).classify(eq(MODEL), any());
    }

    @Test
    void lowSingleItem_isRetire() {
        when(jevClassifierClient.classify(eq(MODEL), any())).thenReturn(pass1(Map.of("single_item", 0.05)));

        AuditOutcome outcome = service.audit(product, settings);

        assertThat(outcome.verdict()).isEqualTo(AuditVerdict.RETIRE);
    }

    @Test
    void passTwoKeepsTheCurrentValue_isReview() {
        when(jevClassifierClient.classify(eq(MODEL), any()))
                .thenReturn(pass1(Map.of("usage", 0.2)))
                .thenReturn(new JevResult("jev-1.14.0", Map.of("usage", choice("Casual", 0.7,
                        Map.of("Casual", 0.7, "Formal", 0.3))), JevUsage.NONE));

        AuditOutcome outcome = service.audit(product, settings);

        assertThat(outcome.verdict()).isEqualTo(AuditVerdict.REVIEW);
        assertThat(outcome.suggestions()).singleElement().satisfies(s -> assertThat(s.differsFromCurrent()).isFalse());
    }

    @Test
    void missingPassOneAnswer_failsTheProduct() {
        Map<String, JevAnswer> answers = new HashMap<>(pass1(Map.of()).answers());
        answers.remove("gender");
        when(jevClassifierClient.classify(eq(MODEL), any())).thenReturn(new JevResult("jev", answers, null));

        assertThatThrownBy(() -> service.audit(product, settings)).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void passTwoChoiceOutsideTheOptions_failsTheProduct() {
        when(jevClassifierClient.classify(eq(MODEL), any()))
                .thenReturn(pass1(Map.of("gender", 0.1)))
                .thenReturn(new JevResult("jev", Map.of("gender", choice("Girls", 0.9, Map.of())), null));

        assertThatThrownBy(() -> service.audit(product, settings)).isInstanceOf(IllegalStateException.class);
    }

    private JevResult pass1(Map<String, Double> overrides) {
        Map<String, JevAnswer> answers = new LinkedHashMap<>();
        for (AuditCheck check : AuditCheck.values()) {
            double probability = overrides.getOrDefault(check.questionId(), 0.95);
            answers.put(check.questionId(), new JevAnswer("noul", probability, null, null, null));
        }
        return new JevResult("jev-1.14.0", answers, new JevUsage(900, 0));
    }

    private JevAnswer choice(String value, double confidence, Map<String, Double> probabilities) {
        return new JevAnswer("choice", null, value, confidence, probabilities);
    }
}
