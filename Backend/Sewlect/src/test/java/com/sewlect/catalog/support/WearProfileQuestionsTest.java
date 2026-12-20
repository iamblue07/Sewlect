package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.WearProfileSubject;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.ai.domain.DecisionModelLimits;
import com.sewlect.common.ai.domain.DecisionQuestion;
import com.sewlect.common.ai.domain.DecisionRequest;
import com.sewlect.common.ai.support.PromptTemplates;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.support.DeepInfraTestProperties;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class WearProfileQuestionsTest {

    private final WearProfileQuestions questions = new WearProfileQuestions(new PromptTemplates());

    @Test
    void build_asksOneChoicePerOpenAttributeOnly() {
        DecisionRequest request = questions.build(subject(GarmentRole.TOP),
                List.of(WearAttribute.WARMTH, WearAttribute.LAYER_TYPE));

        assertThat(request.questions()).containsOnlyKeys("warmth", "layer_type");
        assertThat(request.questions().values()).extracting(DecisionQuestion::type)
                .containsOnly(DecisionQuestion.CHOICE);
    }

    @Test
    void build_theStateHoldsTheTextTheArticleTypeAndTheRoleButNoWearAttribute() {
        DecisionRequest request = questions.build(subject(GarmentRole.TOP), List.of(WearAttribute.WARMTH));

        assertThat(request.state()).containsOnlyKeys(WearProfileQuestions.PRODUCT_STATE);
        assertThat(request.state().get(WearProfileQuestions.PRODUCT_STATE)).isEqualTo(Map.of(
                "description", "A thick grey hoodie with a kangaroo pocket.",
                "name", "Grey Hoodie",
                "article_type", "Sweatshirts",
                "garment_role", "TOP"));
    }

    @Test
    void build_aMissingNameAndArticleType_areLeftOutOfTheState() {
        WearProfileSubject subject = new WearProfileSubject(UUID.randomUUID(), "A plain top.", null, null, null,
                GarmentRole.TOP, null, null, null, null, Map.of());

        DecisionRequest request = questions.build(subject, List.of(WearAttribute.PATTERN_LEVEL));

        assertThat(request.state().get(WearProfileQuestions.PRODUCT_STATE))
                .isEqualTo(Map.of("description", "A plain top.", "garment_role", "TOP"));
    }

    @Test
    void build_everyOptionCarriesADefinition() {
        DecisionRequest request = questions.build(subject(GarmentRole.OUTERWEAR), List.of(WearAttribute.values())
                .stream().filter(attribute -> attribute.appliesTo(GarmentRole.OUTERWEAR)).toList());

        assertThat(request.questions().values()).allSatisfy(question ->
                assertThat(question.criteria().values()).allSatisfy(criterion ->
                        assertThat(criterion).startsWith("The item described ").endsWith(".")));
        assertThat(request.questions().get("layer_type").criteria())
                .containsEntry("HOODED", "The item described is a jacket or sweat jacket with a hood.");
    }

    @Test
    void build_theDefinitionsTheWpNames_areUsedWordForWord() {
        DecisionRequest top = questions.build(subject(GarmentRole.TOP),
                List.of(WearAttribute.LAYER_TYPE, WearAttribute.WARMTH));

        assertThat(top.questions().get("layer_type").criteria().get("BULKY"))
                .contains("a thick knit, sweatshirt or hoodie that can only go under an open jacket or coat");
        assertThat(top.questions().get("warmth").criteria().get("LIGHT"))
                .contains("made for warm weather: thin, breathable, short sleeves or sleeveless");
    }

    @Test
    void build_layerTypeOptions_followTheRole() {
        assertThat(questions.build(subject(GarmentRole.TOP), List.of(WearAttribute.LAYER_TYPE)).questions()
                .get("layer_type").criteria()).containsOnlyKeys("UNDERLAYER", "COLLARED", "BULKY");
        assertThat(questions.build(subject(GarmentRole.OUTERWEAR), List.of(WearAttribute.LAYER_TYPE)).questions()
                .get("layer_type").criteria()).containsOnlyKeys("OPEN", "VEST", "HOODED", "COAT");
    }

    @Test
    void build_anyWarmth_isOfferedOnlyForAccessories() {
        assertThat(questions.build(subject(GarmentRole.ACCESSORY), List.of(WearAttribute.WARMTH)).questions()
                .get("warmth").criteria()).containsOnlyKeys("LIGHT", "MEDIUM", "HEAVY", "ANY");
        assertThat(questions.build(subject(GarmentRole.FOOTWEAR), List.of(WearAttribute.WARMTH)).questions()
                .get("warmth").criteria()).containsOnlyKeys("LIGHT", "MEDIUM", "HEAVY");
    }

    @Test
    void build_anAttributeThatDoesNotApplyToTheRole_isRejected() {
        assertThatThrownBy(() -> questions.build(subject(GarmentRole.FOOTWEAR), List.of(WearAttribute.LAYER_TYPE)))
                .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void build_nothingOpen_isRejected() {
        assertThatThrownBy(() -> questions.build(subject(GarmentRole.TOP), List.of()))
                .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void build_theLargestRequest_fitsDrexMaxV2() {
        DecisionRequest request = questions.build(subject(GarmentRole.TOP), List.of(WearAttribute.WARMTH,
                WearAttribute.FORMALITY_LEVEL, WearAttribute.TRADITION, WearAttribute.PATTERN_LEVEL,
                WearAttribute.LAYER_TYPE));

        assertThat(request.questions()).hasSizeLessThanOrEqualTo(WearProfileQuestions.MAX_QUESTIONS);
        DeepInfraTestProperties.limits().of(DecisionModelLimits.DREX_MAX_V2).check(DecisionModelLimits.DREX_MAX_V2, request);
    }

    private WearProfileSubject subject(GarmentRole role) {
        return new WearProfileSubject(UUID.randomUUID(), "A thick grey hoodie with a kangaroo pocket.", "Grey Hoodie",
                "Sweatshirts", "Casual", role, "casual", null, "solid", "fleece", Map.of());
    }
}
