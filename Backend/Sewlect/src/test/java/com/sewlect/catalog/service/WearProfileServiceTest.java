package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.WearProfileOutcome;
import com.sewlect.catalog.domain.WearProfileSubject;
import com.sewlect.catalog.domain.WearValue;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.catalog.enums.WearSource;
import com.sewlect.catalog.support.WearProfileQuestions;
import com.sewlect.catalog.support.WearProfileResolver;
import com.sewlect.common.ai.domain.DecisionAnswer;
import com.sewlect.common.ai.domain.DecisionRequest;
import com.sewlect.common.ai.domain.DecisionResult;
import com.sewlect.common.ai.domain.DecisionUsage;
import com.sewlect.common.ai.service.DecisionModelClient;
import com.sewlect.common.ai.support.PromptTemplates;
import com.sewlect.common.exception.ExternalServiceException;
import com.sewlect.common.exception.ProviderAccountException;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.LayerType;
import com.sewlect.common.taxonomy.enums.PatternLevel;
import com.sewlect.common.taxonomy.enums.Warmth;
import com.sewlect.common.taxonomy.support.PinnedAttributeValues;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class WearProfileServiceTest {

    private static final String MODEL = "nace-ai/drex-max-v2";

    @Mock
    private DecisionModelClient decisionModelClient;

    private WearProfileService service;

    @BeforeEach
    void setUp() {
        service = new WearProfileService(new WearProfileResolver(new PinnedAttributeValues()),
                new WearProfileQuestions(new PromptTemplates()), decisionModelClient);
    }

    @Test
    void aProductTheRulesSettle_costsNoJudgeCall() {
        WearProfileOutcome outcome = service.profile(subject("Shorts", GarmentRole.BOTTOM, "cotton"), MODEL);

        assertThat(outcome.judged()).isFalse();
        assertThat(outcome.inputTokens()).isZero();
        assertThat(outcome.values()).containsOnlyKeys(WearAttribute.WARMTH, WearAttribute.FORMALITY_LEVEL,
                WearAttribute.TRADITION, WearAttribute.PATTERN_LEVEL, WearAttribute.GARMENT_LENGTH);
        verifyNoInteractions(decisionModelClient);
    }

    @Test
    void openAttributes_areAskedInOneRequestAndTakenWithTheirConfidence() {
        when(decisionModelClient.decide(eq(MODEL), any())).thenReturn(new DecisionResult(MODEL, Map.of(
                "warmth", choice("MEDIUM", 0.81),
                "layer_type", choice("UNDERLAYER", 0.64)), new DecisionUsage(700, 3)));

        WearProfileOutcome outcome = service.profile(subject("Tshirts", GarmentRole.TOP, "cotton"), MODEL);

        ArgumentCaptor<DecisionRequest> request = ArgumentCaptor.forClass(DecisionRequest.class);
        verify(decisionModelClient).decide(eq(MODEL), request.capture());
        assertThat(request.getValue().questions()).containsOnlyKeys("warmth", "layer_type");
        assertThat(outcome.judged()).isTrue();
        assertThat(outcome.inputTokens()).isEqualTo(700);
        assertThat(outcome.outputTokens()).isEqualTo(3);
        assertThat(outcome.values().get(WearAttribute.WARMTH))
                .isEqualTo(new WearValue(Warmth.MEDIUM, WearSource.JUDGE, 0.81));
        assertThat(outcome.values().get(WearAttribute.LAYER_TYPE))
                .isEqualTo(new WearValue(LayerType.UNDERLAYER, WearSource.JUDGE, 0.64));
        assertThat(outcome.values().get(WearAttribute.TRADITION).source()).isEqualTo(WearSource.RULE);
    }

    @Test
    void aLowConfidenceAnswer_isStoredAsIs() {
        when(decisionModelClient.decide(eq(MODEL), any())).thenReturn(new DecisionResult(MODEL, Map.of(
                "warmth", choice("HEAVY", 0.12),
                "layer_type", choice("UNDERLAYER", 0.3)), null));

        WearProfileOutcome outcome = service.profile(subject("Tshirts", GarmentRole.TOP, "cotton"), MODEL);

        assertThat(outcome.values().get(WearAttribute.WARMTH).confidence()).isEqualTo(0.12);
        assertThat(outcome.inputTokens()).isZero();
    }

    @Test
    void aMissingAnswer_failsTheProduct() {
        when(decisionModelClient.decide(eq(MODEL), any()))
                .thenReturn(new DecisionResult(MODEL, Map.of("warmth", choice("MEDIUM", 0.8)), null));

        assertThatThrownBy(() -> service.profile(subject("Tshirts", GarmentRole.TOP, "cotton"), MODEL))
                .isInstanceOf(ExternalServiceException.class)
                .hasMessageContaining("layerType");
    }

    @Test
    void anAnswerOutsideTheRolesOptions_failsTheProduct() {
        when(decisionModelClient.decide(eq(MODEL), any())).thenReturn(new DecisionResult(MODEL, Map.of(
                "warmth", choice("ANY", 0.8),
                "layer_type", choice("HOODED", 0.8)), null));

        assertThatThrownBy(() -> service.profile(subject("Tshirts", GarmentRole.TOP, "cotton"), MODEL))
                .isInstanceOf(ExternalServiceException.class);
    }

    @Test
    void aProviderRefusal_propagates() {
        ProviderAccountException refusal = new ProviderAccountException("DeepInfra", 402, "balance");
        when(decisionModelClient.decide(eq(MODEL), any())).thenThrow(refusal);

        assertThatThrownBy(() -> service.profile(subject("Tshirts", GarmentRole.TOP, "cotton"), MODEL))
                .isSameAs(refusal);
    }

    @Test
    void aManualValue_isKeptAndNotAskedAgain() {
        when(decisionModelClient.decide(eq(MODEL), any())).thenReturn(new DecisionResult(MODEL, Map.of(
                "layer_type", choice("COLLARED", 0.7)), null));
        WearProfileSubject subject = subject("Tshirts", GarmentRole.TOP, "cotton",
                Map.of(WearAttribute.WARMTH, WearValue.manual(Warmth.HEAVY)));

        WearProfileOutcome outcome = service.profile(subject, MODEL);

        ArgumentCaptor<DecisionRequest> request = ArgumentCaptor.forClass(DecisionRequest.class);
        verify(decisionModelClient).decide(eq(MODEL), request.capture());
        assertThat(request.getValue().questions()).containsOnlyKeys("layer_type");
        assertThat(outcome.values().get(WearAttribute.WARMTH)).isEqualTo(WearValue.manual(Warmth.HEAVY));
    }

    @Test
    void aManualValue_winsOverWhatTheRulesWouldSay() {
        WearProfileSubject subject = subject("Shorts", GarmentRole.BOTTOM, "cotton",
                Map.of(WearAttribute.WARMTH, WearValue.manual(Warmth.MEDIUM),
                        WearAttribute.LAYER_TYPE, WearValue.manual(LayerType.COAT)));

        WearProfileOutcome outcome = service.profile(subject, MODEL);

        assertThat(outcome.values().get(WearAttribute.WARMTH)).isEqualTo(WearValue.manual(Warmth.MEDIUM));
        assertThat(outcome.values()).doesNotContainKey(WearAttribute.LAYER_TYPE);
        verifyNoInteractions(decisionModelClient);
    }

    @Test
    void reapplyRules_refreshesRuleAndKeywordValuesButKeepsJudgeAndManualOnes() {
        WearProfileSubject subject = subject("Shorts", GarmentRole.BOTTOM, "cotton", Map.of(
                WearAttribute.WARMTH, WearValue.keyword(Warmth.HEAVY),
                WearAttribute.FORMALITY_LEVEL, WearValue.judge(FormalityLevel.SMART, 0.7),
                WearAttribute.PATTERN_LEVEL, WearValue.manual(PatternLevel.BOLD)));

        WearProfileOutcome outcome = service.reapplyRules(subject);

        assertThat(outcome.judged()).isFalse();
        assertThat(outcome.values().get(WearAttribute.WARMTH).value()).isEqualTo(Warmth.LIGHT);
        assertThat(outcome.values().get(WearAttribute.FORMALITY_LEVEL))
                .isEqualTo(WearValue.judge(FormalityLevel.SMART, 0.7));
        assertThat(outcome.values().get(WearAttribute.PATTERN_LEVEL)).isEqualTo(WearValue.manual(PatternLevel.BOLD));
        assertThat(outcome.values().get(WearAttribute.TRADITION).source()).isEqualTo(WearSource.RULE);
        verifyNoInteractions(decisionModelClient);
    }

    @Test
    void reapplyRules_anOpenAttributeWithoutAValue_staysOpen() {
        WearProfileOutcome outcome = service.reapplyRules(subject("Tshirts", GarmentRole.TOP, "cotton", Map.of()));

        assertThat(outcome.values()).doesNotContainKeys(WearAttribute.WARMTH, WearAttribute.LAYER_TYPE);
        verifyNoInteractions(decisionModelClient);
    }

    private static DecisionAnswer choice(String value, double confidence) {
        return new DecisionAnswer("choice", null, value, confidence, null);
    }

    private static WearProfileSubject subject(String articleType, GarmentRole role, String material) {
        return subject(articleType, role, material, Map.of());
    }

    private static WearProfileSubject subject(String articleType, GarmentRole role, String material,
                                              Map<WearAttribute, WearValue> current) {
        return new WearProfileSubject(UUID.randomUUID(), "A " + articleType, "Name", articleType, "Casual", role,
                "casual", null, "solid", material, current);
    }
}
