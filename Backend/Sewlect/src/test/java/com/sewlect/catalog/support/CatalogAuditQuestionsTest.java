package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.AuditedProduct;
import com.sewlect.catalog.domain.VocabularyEntry;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.common.ai.domain.DecisionModelLimits;
import com.sewlect.common.ai.domain.DecisionQuestion;
import com.sewlect.common.ai.domain.DecisionRequest;
import com.sewlect.common.ai.enums.PromptName;
import com.sewlect.common.ai.support.PromptTemplates;
import com.sewlect.common.taxonomy.support.PinnedAttributeValues;
import com.sewlect.support.DeepInfraTestProperties;
import org.junit.jupiter.api.Test;

import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;

class CatalogAuditQuestionsTest {

    private final CatalogAuditQuestions questions = new CatalogAuditQuestions(new AuditAttributePins(new PinnedAttributeValues()),
            new PromptTemplates());

    @Test
    void pass1_asksOneYesNoQuestionPerCheckAndPutsTheProductInTheState() {
        AuditedProduct product = new AuditedProduct(UUID.randomUUID(), "A navy cotton shirt with long sleeves.",
                "Navy Shirt", "Men", "Shirts", "Navy Blue", "Casual");

        DecisionRequest request = questions.pass1(product);

        assertThat(request.questions()).containsOnlyKeys("single_item", "name", "gender", "article_type",
                "base_colour", "usage");
        assertThat(request.questions().values()).extracting(DecisionQuestion::type).containsOnly(DecisionQuestion.NOUL);
        assertThat(request.questions().get("article_type").instructions()).contains("product.article_type");
        @SuppressWarnings("unchecked")
        Map<String, Object> state = (Map<String, Object>) request.state().get(CatalogAuditQuestions.PRODUCT_STATE);
        assertThat(state).containsEntry("description", "A navy cotton shirt with long sleeves.")
                .containsEntry("name", "Navy Shirt")
                .containsEntry("article_type", "Shirts")
                .containsEntry("base_colour", "Navy Blue");
    }

    @Test
    void pass1_singleItemAsksForOneItemWornVisiblyAsPartOfAnOutfit() {
        AuditedProduct product = new AuditedProduct(UUID.randomUUID(), "A lace camisole with thin straps.",
                "Lace Top", "Women", "Tops", "Black", "Casual");

        DecisionQuestion singleItem = questions.pass1(product).questions().get("single_item");

        assertThat(singleItem.type()).isEqualTo(DecisionQuestion.NOUL);
        assertThat(singleItem.instructions()).isEqualTo("Read product.description. Decide whether it describes "
                + "exactly one fashion product that is worn visibly as part of an outfit.");
        assertThat(singleItem.criteria()).containsEntry("true", "product.description describes one garment, pair of "
                + "footwear or fashion accessory that is worn visibly as part of an outfit.");
        assertThat(singleItem.criteria()).containsEntry("false", "product.description describes underwear, "
                + "lingerie, nightwear or loungewear, makeup or cosmetics, a fragrance, a personal care or grooming "
                + "product, something that is not worn, several products or a set sold together, or no product at all.");
    }

    @Test
    void bothPasses_fitTheLimitsOfDrexMaxAndOfAnUnlistedModel() {
        AuditedProduct product = new AuditedProduct(UUID.randomUUID(), "A navy cotton shirt with long sleeves.",
                "Navy Shirt", "Men", "Shirts", "Navy Blue", "Casual");
        for (String model : List.of(DecisionModelLimits.DREX_MAX_V2, "example/unlisted-judge")) {
            DecisionModelLimits limits = DeepInfraTestProperties.limits().of(model);
            AuditOptionSelector selector = new AuditOptionSelector();
            Map<AuditAttribute, List<String>> options = new EnumMap<>(AuditAttribute.class);
            for (AuditAttribute attribute : AuditAttribute.values()) {
                options.put(attribute, selector.select(vocabulary(300), product.value(attribute),
                        limits.maxChoiceOptions()));
            }

            DecisionRequest pass1 = questions.pass1(product);
            DecisionRequest pass2 = questions.pass2(product, options);

            assertThat(pass1.questions()).hasSizeLessThanOrEqualTo(limits.maxQuestions());
            assertThat(pass2.questions()).hasSizeLessThanOrEqualTo(limits.maxQuestions());
            limits.check(model, pass1);
            limits.check(model, pass2);
        }
    }

    @Test
    void pass1_skipsTheQuestionsOfMissingValues() {
        AuditedProduct product = new AuditedProduct(UUID.randomUUID(), "A navy shirt.", null, "Men", "Shirts",
                null, "Casual");

        DecisionRequest request = questions.pass1(product);

        assertThat(request.questions()).containsOnlyKeys("single_item", "gender", "article_type", "usage");
    }

    @Test
    void pass2_asksOneChoicePerLowAttributeWithItsOptions() {
        AuditedProduct product = new AuditedProduct(UUID.randomUUID(), "A navy shirt.", "Navy Shirt", "Men",
                "Tshirts", "Navy Blue", "Casual");

        DecisionRequest request = questions.pass2(product, Map.of(AuditAttribute.ARTICLE_TYPE, List.of("Shirts", "Tshirts")));

        assertThat(request.questions()).containsOnlyKeys("article_type");
        DecisionQuestion choice = request.questions().get("article_type");
        assertThat(choice.type()).isEqualTo(DecisionQuestion.CHOICE);
        assertThat(choice.criteria()).containsOnlyKeys("Shirts", "Tshirts");
    }
    @Test
    void pass2_stateHoldsOnlyTheDescriptionAndTheWordingReferencesNothingElse() {
        AuditedProduct product = new AuditedProduct(UUID.randomUUID(), "A navy shirt.", "Navy Shirt", "Men",
                "Tshirts", "Navy Blue", "Casual");
        Map<AuditAttribute, List<String>> options = Map.of(
                AuditAttribute.GENDER, List.of("Men", "Women"),
                AuditAttribute.ARTICLE_TYPE, List.of("Shirts", "Tshirts"),
                AuditAttribute.BASE_COLOUR, List.of("Navy Blue", "Black"),
                AuditAttribute.USAGE, List.of("Casual", "Formal"));

        DecisionRequest request = questions.pass2(product, options);

        assertThat(request.state()).containsOnlyKeys(CatalogAuditQuestions.PRODUCT_STATE);
        assertThat(request.state().get(CatalogAuditQuestions.PRODUCT_STATE))
                .isEqualTo(Map.of("description", "A navy shirt."));
        assertThat(request.questions().values()).allSatisfy(question -> {
            assertThat(question.instructions()).contains("product.description")
                    .doesNotContain("product.name", "product.gender", "product.article_type",
                            "product.base_colour", "product.usage");
            assertThat(question.criteria().values()).noneMatch(criterion -> criterion.contains("product."));
        });
    }

    @Test
    void pass1_aPinnedArticleType_neverAsksTheUsage() {
        AuditedProduct product = new AuditedProduct(UUID.randomUUID(), "A cotton kurta for casual outings.",
                "Blue Kurta", "Men", "Kurtas", "Blue", "Ethnic");

        DecisionRequest request = questions.pass1(product);

        assertThat(request.questions()).containsOnlyKeys("single_item", "name", "gender", "article_type",
                "base_colour");
        assertThat(questions.pinned(product, AuditAttribute.USAGE)).isTrue();
        assertThat(questions.pinned(product, AuditAttribute.GENDER)).isFalse();
    }

    @Test
    void pass2_aPinnedAttribute_isNeverOffered() {
        AuditedProduct product = new AuditedProduct(UUID.randomUUID(), "A cotton kurta for casual outings.",
                "Blue Kurta", "Men", "Kurtas", "Blue", "Casual");

        DecisionRequest request = questions.pass2(product, Map.of(
                AuditAttribute.USAGE, List.of("Casual", "Ethnic"),
                AuditAttribute.BASE_COLOUR, List.of("Blue", "Navy Blue")));

        assertThat(request.questions()).containsOnlyKeys("base_colour");
    }

    @Test
    void pass2_usageCriteriaCarryTheirDefinitionsAndAnUndefinedValueKeepsThePlainWording() {
        AuditedProduct product = new AuditedProduct(UUID.randomUUID(), "A white cotton shirt.", "White Shirt",
                "Men", "Shirts", "White", "Casual");

        DecisionQuestion usage = questions.pass2(product, Map.of(AuditAttribute.USAGE,
                List.of("Casual", "Ethnic", "NA"))).questions().get("usage");

        assertThat(usage.criteria()).containsEntry("Ethnic", "The item described suits the usage Ethnic: "
                + "traditional South Asian or other cultural wear, such as kurtas, sarees, salwar, lehengas, "
                + "dupattas or juttis, whatever the occasion.");
        assertThat(usage.criteria().get("Casual")).startsWith("The item described suits the usage Casual: ");
        assertThat(usage.criteria()).containsEntry("NA", "The item described suits the usage NA.");
        assertThat(new PromptTemplates().hasSection(PromptName.CATALOG_AUDIT_QUESTIONS, "usage.NA")).isFalse();
    }

    @Test
    void pass2_articleTypeNotAsked_isInTheStateAndTheInstructions() {
        AuditedProduct product = new AuditedProduct(UUID.randomUUID(), "A white cotton shirt.", "White Shirt",
                "Men", "Shirts", "White", "Casual");

        DecisionRequest request = questions.pass2(product, Map.of(AuditAttribute.USAGE, List.of("Casual", "Formal")));

        assertThat(request.state().get(CatalogAuditQuestions.PRODUCT_STATE))
                .isEqualTo(Map.of("description", "A white cotton shirt.", "article_type", "Shirts"));
        assertThat(request.questions().get("usage").instructions())
                .startsWith("Using product.description and product.article_type, ");
    }

    @Test
    void pass2_articleTypeAsked_isLeftOutOfTheStateAndTheInstructions() {
        AuditedProduct product = new AuditedProduct(UUID.randomUUID(), "A white cotton shirt.", "White Shirt",
                "Men", "Shirts", "White", "Casual");

        DecisionRequest request = questions.pass2(product, Map.of(
                AuditAttribute.ARTICLE_TYPE, List.of("Shirts", "Tshirts"),
                AuditAttribute.USAGE, List.of("Casual", "Formal")));

        assertThat(request.state().get(CatalogAuditQuestions.PRODUCT_STATE))
                .isEqualTo(Map.of("description", "A white cotton shirt."));
        assertThat(request.questions().values()).allSatisfy(question ->
                assertThat(question.instructions()).startsWith("Using only product.description, "));
    }

    @Test
    void pass2_unknownArticleType_isLeftOutOfTheState() {
        AuditedProduct product = new AuditedProduct(UUID.randomUUID(), "A white cotton shirt.", null, "Men", null,
                "White", "Casual");

        DecisionRequest request = questions.pass2(product, Map.of(AuditAttribute.USAGE, List.of("Casual", "Formal")));

        assertThat(request.state().get(CatalogAuditQuestions.PRODUCT_STATE))
                .isEqualTo(Map.of("description", "A white cotton shirt."));
        assertThat(request.questions().get("usage").instructions()).startsWith("Using only product.description, ");
    }

    private List<VocabularyEntry> vocabulary(int size) {
        return IntStream.range(0, size).mapToObj(i -> new VocabularyEntry("value-" + i, 1000L - i)).toList();
    }
}
