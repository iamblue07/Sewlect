package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.AuditedProduct;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.common.ai.domain.DecisionQuestion;
import com.sewlect.common.ai.domain.DecisionRequest;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Component
@AllArgsConstructor
public class CatalogAuditQuestions {

    public static final String PRODUCT_STATE = "product";

    public static final Map<String, String> USAGE_DEFINITIONS = Map.of(
            "Casual", "relaxed everyday wear for informal settings, such as t-shirts, jeans, casual shirts, "
                    + "sneakers or everyday bags",
            "Ethnic", "traditional South Asian or other cultural wear, such as kurtas, sarees, salwar, lehengas, "
                    + "dupattas or juttis, whatever the occasion",
            "Formal", "business or formal wear, such as suits, blazers, formal shirts and trousers, ties or "
                    + "formal shoes",
            "Sports", "athletic wear made for exercise or sport, such as gym and running wear, track pants, "
                    + "sports shoes or sports bags",
            "Smart Casual", "polished but relaxed wear between casual and formal, such as chinos, polo shirts or "
                    + "loafers",
            "Party", "dressy wear for parties and evenings out, such as sequinned, embellished or statement pieces",
            "Travel", "items made for travelling, such as luggage, trolley and duffel bags or travel accessories",
            "Home", "wear for staying at home, such as house slippers or loungewear"
    );

    private final AuditAttributePins pins;

    public boolean pinned(AuditedProduct product, AuditAttribute attribute) {
        return pins.pinned(product.articleType(), attribute);
    }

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
            if (product.value(attribute) != null && !pinned(product, attribute)) {
                AuditCheck check = AuditCheck.of(attribute);
                questions.put(check.questionId(), attributeQuestion(attribute));
            }
        }
        return new DecisionRequest(state(product), questions);
    }

    public DecisionRequest pass2(AuditedProduct product, Map<AuditAttribute, List<String>> options) {
        boolean articleTypeInState = product.articleType() != null && !options.containsKey(AuditAttribute.ARTICLE_TYPE);
        Map<String, DecisionQuestion> questions = new LinkedHashMap<>();
        options.forEach((attribute, values) -> {
            if (pinned(product, attribute)) {
                return;
            }
            Map<String, String> criteria = new LinkedHashMap<>();
            values.forEach(value -> criteria.put(value, optionCriterion(attribute, value)));
            questions.put(AuditCheck.of(attribute).questionId(),
                    DecisionQuestion.choice(choiceInstructions(attribute, articleTypeInState), criteria));
        });
        return new DecisionRequest(pass2State(product, articleTypeInState), questions);
    }

    private Map<String, Object> pass2State(AuditedProduct product, boolean articleTypeInState) {
        Map<String, Object> values = new LinkedHashMap<>();
        values.put("description", product.description());
        if (articleTypeInState) {
            values.put(AuditAttribute.ARTICLE_TYPE.stateKey(), product.articleType());
        }
        return Map.of(PRODUCT_STATE, values);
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

    private String choiceInstructions(AuditAttribute attribute, boolean articleTypeInState) {
        String source = articleTypeInState
                ? "Using product.description and product.article_type"
                : "Using only product.description";
        return switch (attribute) {
            case GENDER -> source + ", choose the gender the item described is made for.";
            case ARTICLE_TYPE -> source + ", choose the article type of the item described.";
            case BASE_COLOUR -> source + ", choose the main colour of the item described.";
            case USAGE -> source + ", choose the usage the item described suits best.";
        };
    }

    private String optionCriterion(AuditAttribute attribute, String value) {
        return switch (attribute) {
            case GENDER -> "The item described is made for " + value + ".";
            case ARTICLE_TYPE -> "The item described is of the article type " + value + ".";
            case BASE_COLOUR -> "The main colour of the item described is " + value + ".";
            case USAGE -> usageCriterion(value);
        };
    }

    private String usageCriterion(String value) {
        String definition = USAGE_DEFINITIONS.get(value);
        return definition == null
                ? "The item described suits the usage " + value + "."
                : "The item described suits the usage " + value + ": " + definition + ".";
    }
}
