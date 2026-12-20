package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.AuditedProduct;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.common.ai.domain.DecisionQuestion;
import com.sewlect.common.ai.domain.DecisionRequest;
import com.sewlect.common.ai.enums.PromptName;
import com.sewlect.common.ai.support.PromptTemplates;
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

    private final AuditAttributePins pins;
    private final PromptTemplates promptTemplates;

    public boolean pinned(AuditedProduct product, AuditAttribute attribute) {
        return pins.pinned(product.articleType(), attribute);
    }

    public DecisionRequest pass1(AuditedProduct product) {
        Map<String, DecisionQuestion> questions = new LinkedHashMap<>();
        questions.put(AuditCheck.SINGLE_ITEM.questionId(), noul("single-item"));
        if (product.name() != null) {
            questions.put(AuditCheck.NAME.questionId(), noul("name"));
        }
        for (AuditAttribute attribute : AuditAttribute.values()) {
            if (product.value(attribute) != null && !pinned(product, attribute)) {
                AuditCheck check = AuditCheck.of(attribute);
                questions.put(check.questionId(), noul(attribute.name()));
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

    private DecisionQuestion noul(String question) {
        return DecisionQuestion.noul(text(question + ".instructions"), text(question + ".true"),
                text(question + ".false"));
    }

    private String choiceInstructions(AuditAttribute attribute, boolean articleTypeInState) {
        String source = text(articleTypeInState ? "source.with-article-type" : "source.description-only");
        return promptTemplates.renderSection(PromptName.CATALOG_AUDIT_QUESTIONS, attribute.name() + ".choose",
                Map.of("source", source));
    }

    private String optionCriterion(AuditAttribute attribute, String value) {
        String definition = "usage." + value;
        if (attribute == AuditAttribute.USAGE
                && promptTemplates.hasSection(PromptName.CATALOG_AUDIT_QUESTIONS, definition)) {
            return promptTemplates.renderSection(PromptName.CATALOG_AUDIT_QUESTIONS, "USAGE.defined-option",
                    Map.of("value", value, "definition", text(definition)));
        }
        return promptTemplates.renderSection(PromptName.CATALOG_AUDIT_QUESTIONS, attribute.name() + ".option",
                Map.of("value", value));
    }

    private String text(String section) {
        return promptTemplates.renderSection(PromptName.CATALOG_AUDIT_QUESTIONS, section);
    }
}
