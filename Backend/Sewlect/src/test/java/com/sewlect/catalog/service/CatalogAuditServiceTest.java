package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.AuditOutcome;
import com.sewlect.catalog.domain.AuditRunSettings;
import com.sewlect.catalog.domain.AuditSuggestion;
import com.sewlect.catalog.domain.AuditedProduct;
import com.sewlect.catalog.domain.VocabularyEntry;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.support.AuditAttributePins;
import com.sewlect.catalog.support.AuditOptionSelector;
import com.sewlect.catalog.support.AuditVerdictResolver;
import com.sewlect.catalog.support.CatalogAuditQuestions;
import com.sewlect.common.ai.domain.DecisionAnswer;
import com.sewlect.common.ai.domain.DecisionQuestion;
import com.sewlect.common.ai.domain.DecisionRequest;
import com.sewlect.common.ai.domain.DecisionResult;
import com.sewlect.common.ai.domain.DecisionUsage;
import com.sewlect.common.ai.service.DecisionModelClient;
import com.sewlect.common.ai.support.PromptTemplates;
import com.sewlect.common.taxonomy.support.PinnedAttributeValues;
import com.sewlect.support.DeepInfraTestProperties;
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

    private static final String MODEL = "nace-ai/drex-max-v2";

    @Mock
    private DecisionModelClient decisionModelClient;

    private CatalogAuditService service;
    private AuditRunSettings settings;
    private final AuditedProduct product = new AuditedProduct(UUID.randomUUID(), "A white cotton t-shirt.",
            "White Tee", "Men", "Shirts", "White", "Casual");

    @BeforeEach
    void setUp() {
        CatalogAuditQuestions questions = new CatalogAuditQuestions(new AuditAttributePins(new PinnedAttributeValues()),
                new PromptTemplates());
        service = new CatalogAuditService(decisionModelClient, questions, new AuditOptionSelector(),
                new AuditVerdictResolver(), DeepInfraTestProperties.withKey("key"));
        settings = new AuditRunSettings(MODEL, Map.of(AuditCheck.ARTICLE_TYPE, 0.6), Map.of(
                AuditAttribute.GENDER, List.of(new VocabularyEntry("Men", 10), new VocabularyEntry("Women", 9)),
                AuditAttribute.ARTICLE_TYPE, List.of(new VocabularyEntry("Tshirts", 10), new VocabularyEntry("Shirts", 8)),
                AuditAttribute.BASE_COLOUR, List.of(new VocabularyEntry("White", 10), new VocabularyEntry("Black", 9)),
                AuditAttribute.USAGE, List.of(new VocabularyEntry("Casual", 10), new VocabularyEntry("Formal", 3))));
    }

    @Test
    void everyCheckPasses_onlyPassOneIsAskedAndTheVerdictIsOk() {
        when(decisionModelClient.decide(eq(MODEL), any())).thenReturn(pass1(Map.of()));

        AuditOutcome outcome = service.audit(product, settings);

        assertThat(outcome.verdict()).isEqualTo(AuditVerdict.OK);
        assertThat(outcome.suggestions()).isEmpty();
        assertThat(outcome.scores()).hasSize(6);
        assertThat(outcome.inputTokens()).isEqualTo(900);
        verify(decisionModelClient, times(1)).decide(eq(MODEL), any());
    }

    @Test
    void lowArticleType_asksPassTwoForThatAttributeOnlyAndStoresTheChoice() {
        when(decisionModelClient.decide(eq(MODEL), any()))
                .thenReturn(pass1(Map.of("article_type", 0.55)))
                .thenReturn(new DecisionResult("nace-ai/drex-max-v2", Map.of("article_type", choice("Tshirts", 0.92,
                        Map.of("Tshirts", 0.92, "Shirts", 0.08))), new DecisionUsage(400, 0)));

        AuditOutcome outcome = service.audit(product, settings);

        ArgumentCaptor<DecisionRequest> requests = ArgumentCaptor.forClass(DecisionRequest.class);
        verify(decisionModelClient, times(2)).decide(eq(MODEL), requests.capture());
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
    void passOne_sendsTheOutfitItemWordingForSingleItem() {
        when(decisionModelClient.decide(eq(MODEL), any())).thenReturn(pass1(Map.of()));

        service.audit(product, settings);

        ArgumentCaptor<DecisionRequest> request = ArgumentCaptor.forClass(DecisionRequest.class);
        verify(decisionModelClient).decide(eq(MODEL), request.capture());
        DecisionQuestion singleItem = request.getValue().questions().get("single_item");
        assertThat(singleItem.instructions()).contains("worn visibly as part of an outfit");
        assertThat(singleItem.criteria().get("false")).contains("underwear", "lingerie", "nightwear", "cosmetics",
                "a fragrance", "a personal care or grooming product");
    }

    @Test
    void lowNameOnly_hasNoPassTwoAndIsReview() {
        when(decisionModelClient.decide(eq(MODEL), any())).thenReturn(pass1(Map.of("name", 0.1)));

        AuditOutcome outcome = service.audit(product, settings);

        assertThat(outcome.verdict()).isEqualTo(AuditVerdict.REVIEW);
        verify(decisionModelClient, times(1)).decide(eq(MODEL), any());
    }

    @Test
    void lowSingleItem_isRetire() {
        when(decisionModelClient.decide(eq(MODEL), any())).thenReturn(pass1(Map.of("single_item", 0.05)));

        AuditOutcome outcome = service.audit(product, settings);

        assertThat(outcome.verdict()).isEqualTo(AuditVerdict.RETIRE);
    }

    @Test
    void passTwoKeepsTheCurrentValue_isReview() {
        when(decisionModelClient.decide(eq(MODEL), any()))
                .thenReturn(pass1(Map.of("usage", 0.2)))
                .thenReturn(new DecisionResult("nace-ai/drex-max-v2", Map.of("usage", choice("Casual", 0.7,
                        Map.of("Casual", 0.7, "Formal", 0.3))), DecisionUsage.NONE));

        AuditOutcome outcome = service.audit(product, settings);

        assertThat(outcome.verdict()).isEqualTo(AuditVerdict.REVIEW);
        assertThat(outcome.suggestions()).singleElement().satisfies(s -> assertThat(s.differsFromCurrent()).isFalse());
    }

    @Test
    void missingPassOneAnswer_failsTheProduct() {
        Map<String, DecisionAnswer> answers = new HashMap<>(pass1(Map.of()).answers());
        answers.remove("gender");
        when(decisionModelClient.decide(eq(MODEL), any())).thenReturn(new DecisionResult("nace-ai/drex-max-v2", answers, null));

        assertThatThrownBy(() -> service.audit(product, settings)).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void passTwoChoiceOutsideTheOptions_failsTheProduct() {
        when(decisionModelClient.decide(eq(MODEL), any()))
                .thenReturn(pass1(Map.of("gender", 0.1)))
                .thenReturn(new DecisionResult("nace-ai/drex-max-v2", Map.of("gender", choice("Girls", 0.9, Map.of())), null));

        assertThatThrownBy(() -> service.audit(product, settings)).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void pinnedArticleType_theUsageIsNeitherScoredNorOfferedEvenWhenItDiffersFromThePin() {
        AuditedProduct kurta = new AuditedProduct(UUID.randomUUID(), "A cotton kurta for casual outings.",
                "Blue Kurta", "Men", "Kurtas", "White", "Casual");
        when(decisionModelClient.decide(eq(MODEL), any()))
                .thenReturn(pass1(Map.of("usage", 0.01, "base_colour", 0.1)))
                .thenReturn(new DecisionResult("nace-ai/drex-max-v2", Map.of("base_colour", choice("Black", 0.9,
                        Map.of("Black", 0.9, "White", 0.1))), DecisionUsage.NONE));

        AuditOutcome outcome = service.audit(kurta, settings);

        ArgumentCaptor<DecisionRequest> requests = ArgumentCaptor.forClass(DecisionRequest.class);
        verify(decisionModelClient, times(2)).decide(eq(MODEL), requests.capture());
        assertThat(requests.getAllValues().get(0).questions()).doesNotContainKey("usage");
        assertThat(requests.getAllValues().get(1).questions()).containsOnlyKeys("base_colour");
        assertThat(requests.getAllValues().get(1).state().get(CatalogAuditQuestions.PRODUCT_STATE))
                .isEqualTo(Map.of("description", "A cotton kurta for casual outings.", "article_type", "Kurtas"));
        assertThat(outcome.scores()).doesNotContainKey(AuditCheck.USAGE);
        assertThat(outcome.suggestions()).extracting(AuditSuggestion::attribute).containsExactly(AuditAttribute.BASE_COLOUR);
    }

    @Test
    void pinnedArticleType_allOtherChecksPass_isOkWithoutAPassTwo() {
        AuditedProduct kurta = new AuditedProduct(UUID.randomUUID(), "A cotton kurta for casual outings.",
                "Blue Kurta", "Men", "Kurtas", "White", "Casual");
        when(decisionModelClient.decide(eq(MODEL), any())).thenReturn(pass1(Map.of("usage", 0.01)));

        AuditOutcome outcome = service.audit(kurta, settings);

        assertThat(outcome.verdict()).isEqualTo(AuditVerdict.OK);
        verify(decisionModelClient, times(1)).decide(eq(MODEL), any());
    }

    private DecisionResult pass1(Map<String, Double> overrides) {
        Map<String, DecisionAnswer> answers = new LinkedHashMap<>();
        for (AuditCheck check : AuditCheck.values()) {
            double probability = overrides.getOrDefault(check.questionId(), 0.95);
            answers.put(check.questionId(), new DecisionAnswer("noul", probability, null, null, null));
        }
        return new DecisionResult("nace-ai/drex-max-v2", answers, new DecisionUsage(900, 0));
    }

    private DecisionAnswer choice(String value, double confidence, Map<String, Double> probabilities) {
        return new DecisionAnswer("choice", null, value, confidence, probabilities);
    }
}
