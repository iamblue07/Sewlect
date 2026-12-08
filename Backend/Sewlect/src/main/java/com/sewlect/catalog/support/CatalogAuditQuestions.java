package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.AuditedProduct;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.common.ai.domain.DecisionQuestion;
import com.sewlect.common.ai.domain.DecisionRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Component
public class CatalogAuditQuestions {

    public static final String PRODUCT_STATE = "product";

    public DecisionRequest pass1(AuditedProduct product) {
        Map<String, DecisionQuestion> questions = new LinkedHashMap<>();
        questions.put(AuditCheck.SINGLE_ITEM.questionId(), DecisionQuestion.noul(
                "Read product.description. Decide whether it describes exactly one fashion product that is worn "
                        + "visibly as part of an outfit.",
                "product.description describes one garment, pair of footwear or fashion accessory that is worn "
                        + "visibly as part of an outfit.",
                "product.description describes underwear, lingerie, nightwear or loungewear, makeup or cosmetics, "
                        + "a fragrance, a personal care or grooming product, something that is not worn, several "
                        + "products or a set sold together, or no product at all."));
        if (product.name() != null) {
            questions.put(AuditCheck.NAME.questionId(), DecisionQuestion.noul(
                    "Compare product.name with product.description. Decide whether product.name names the same "
                            + "kind of item that product.description describes.",
                    "product.name names the same kind of item that product.description describes.",
                    "product.name names a different kind of item than the one product.description describes."));
        }
        for (AuditAttribute attribute : AuditAttribute.values()) {
            if (product.value(attribute) != null) {
                AuditCheck check = AuditCheck.of(attribute);
                questions.put(check.questionId(), attributeQuestion(attribute));
            }
        }
        return new DecisionRequest(state(product), questions);
    }

    public DecisionRequest pass2(AuditedProduct product, Map<AuditAttribute, List<String>> options) {
        Map<String, DecisionQuestion> questions = new LinkedHashMap<>();
        options.forEach((attribute, values) -> {
            Map<String, String> criteria = new LinkedHashMap<>();
            values.forEach(value -> criteria.put(value, optionCriterion(attribute, value)));
            questions.put(AuditCheck.of(attribute).questionId(),
                    DecisionQuestion.choice(choiceInstructions(attribute), criteria));
        });
        return new DecisionRequest(descriptionState(product), questions);
    }

    private Map<String, Object> descriptionState(AuditedProduct product) {
        return Map.of(PRODUCT_STATE, Map.of("description", product.description()));
    }

    private Map<String, Object> state(AuditedProduct product) {
        Map<String, Object> values = new LinkedHashMap<>();
        values.put("description", product.description());
        putIfPresent(values, "name", product.name());
        for (AuditAttribute attribute : AuditAttribute.values()) {
            putIfPresent(values, attribute.stateKey(), product.value(attribute));
        }
        return Map.of(PRODUCT_STATE, values);
    }

    private void putIfPresent(Map<String, Object> values, String key, @Nullable String value) {
        if (value != null) {
            values.put(key, value);
        }
    }

    private DecisionQuestion attributeQuestion(AuditAttribute attribute) {
        return switch (attribute) {
            case GENDER -> DecisionQuestion.noul(
                    "Using product.description, decide whether the item described is made for product.gender.",
                    "The item described is made for product.gender.",
                    "The item described is made for a different gender than product.gender.");
            case ARTICLE_TYPE -> DecisionQuestion.noul(
                    "Using product.description, decide whether the item described is of the article type "
                            + "product.article_type.",
                    "The item described is of the article type product.article_type.",
                    "The item described is a different kind of item than product.article_type.");
            case BASE_COLOUR -> DecisionQuestion.noul(
                    "Using product.description, decide whether the main colour of the item described is "
                            + "product.base_colour.",
                    "The main colour of the item described is product.base_colour.",
                    "The main colour of the item described is not product.base_colour.");
            case USAGE -> DecisionQuestion.noul(
                    "Using product.description, decide whether the item described suits the usage "
                            + "product.usage.",
                    "The item described suits the usage product.usage.",
                    "The item described is meant for a different usage than product.usage.");
        };
    }

    private String choiceInstructions(AuditAttribute attribute) {
        return switch (attribute) {
            case GENDER -> "Using only product.description, choose the gender the item described is made for.";
            case ARTICLE_TYPE -> "Using only product.description, choose the article type of the item described.";
            case BASE_COLOUR -> "Using only product.description, choose the main colour of the item described.";
            case USAGE -> "Using only product.description, choose the usage the item described suits best.";
        };
    }

    private String optionCriterion(AuditAttribute attribute, String value) {
        return switch (attribute) {
            case GENDER -> "The item described is made for " + value + ".";
            case ARTICLE_TYPE -> "The item described is of the article type " + value + ".";
            case BASE_COLOUR -> "The main colour of the item described is " + value + ".";
            case USAGE -> "The item described suits the usage " + value + ".";
        };
    }
}
