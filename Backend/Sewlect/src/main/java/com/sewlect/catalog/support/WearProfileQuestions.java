package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.WearProfileSubject;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.ai.domain.DecisionQuestion;
import com.sewlect.common.ai.domain.DecisionRequest;
import com.sewlect.common.ai.enums.PromptName;
import com.sewlect.common.ai.support.PromptTemplates;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.Collection;
import java.util.LinkedHashMap;
import java.util.Map;

@Component
@AllArgsConstructor
public class WearProfileQuestions {

    public static final String PRODUCT_STATE = "product";
    // One question per wear attribute: it grows only when an attribute is added in code.
    public static final int MAX_QUESTIONS = 6;

    private final PromptTemplates promptTemplates;

    public DecisionRequest build(WearProfileSubject subject, Collection<WearAttribute> open) {
        if (open.isEmpty() || open.size() > MAX_QUESTIONS) {
            throw new IllegalArgumentException("A wear-profile request asks 1 to " + MAX_QUESTIONS
                    + " questions, not " + open.size());
        }
        Map<String, DecisionQuestion> questions = new LinkedHashMap<>();
        for (WearAttribute attribute : open) {
            Map<String, String> criteria = new LinkedHashMap<>();
            attribute.options(subject.garmentRole()).forEach(option -> criteria.put(option.name(),
                    text(attribute.questionId() + "." + option.name())));
            if (criteria.isEmpty()) {
                throw new IllegalArgumentException(attribute.key() + " does not apply to "
                        + subject.garmentRole());
            }
            questions.put(attribute.questionId(), DecisionQuestion.choice(instructions(attribute), criteria));
        }
        return new DecisionRequest(state(subject), questions);
    }

    private String instructions(WearAttribute attribute) {
        return promptTemplates.renderSection(PromptName.CATALOG_WEAR_PROFILE_QUESTIONS, "instructions",
                Map.of("question", text(attribute.questionId())));
    }

    private String text(String section) {
        return promptTemplates.renderSection(PromptName.CATALOG_WEAR_PROFILE_QUESTIONS, section);
    }

    private Map<String, Object> state(WearProfileSubject subject) {
        Map<String, Object> values = new LinkedHashMap<>();
        values.put("description", subject.description());
        if (subject.name() != null) {
            values.put("name", subject.name());
        }
        if (subject.articleType() != null) {
            values.put("article_type", subject.articleType());
        }
        values.put("garment_role", subject.garmentRole().name());
        return Map.of(PRODUCT_STATE, values);
    }
}
