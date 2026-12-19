package com.sewlect.outfit.domain;

import com.sewlect.outfit.enums.RelaxableRule;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;

import java.util.Arrays;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

class RelaxedRulesJsonTest {

    private static final String BLUEPRINTS = """
            "blueprints": [{"slots": [{"role": "TOP", "description": "a jumper"},
                                      {"role": "BOTTOM", "description": "a skirt"},
                                      {"role": "FOOTWEAR", "description": "sandals"}]}]""";

    private final JsonMapper mapper = JsonMapper.builder().build();

    @Test
    void structuredQuery_readsTheWaivedRules() {
        StructuredPromptQuery query = structured("\"relaxedRules\": [\"WARMTH\", \"FORMALITY\"]");

        assertThat(query.relaxedRules()).containsExactly(RelaxableRule.WARMTH, RelaxableRule.FORMALITY);
        assertThat(query.blueprints()).hasSize(1);
    }

    @Test
    void structuredQuery_dropsUnknownNullAndRepeatedRules() {
        StructuredPromptQuery query = structured(
                "\"relaxedRules\": [\"ONE_BOLD\", null, \"WARMTH\", \"WARMTH\", \"tradition\"]");

        assertThat(query.relaxedRules()).containsExactly(RelaxableRule.WARMTH);
    }

    @Test
    void structuredQuery_missingOrNullRules_meanNoneAreWaived() {
        assertThat(structured("\"generic\": false").relaxedRules()).isEmpty();
        assertThat(structured("\"relaxedRules\": null").relaxedRules()).isEmpty();
    }

    @Test
    void inferredQuery_readsAndCleansTheWaivedRulesToo() {
        PromptInferredQuery query = mapper.readValue("{" + BLUEPRINTS
                        + ", \"genders\": [\"Women\"], \"budget\": 80, \"relaxedRules\": [\"FORMALITY\", \"SHOUT\"]}",
                PromptInferredQuery.class);

        assertThat(query.relaxedRules()).containsExactly(RelaxableRule.FORMALITY);
        assertThat(query.generic()).isFalse();
    }

    @Test
    void cleaned_keepsTheFirstOccurrenceOrder() {
        assertThat(RelaxableRule.cleaned(Arrays.asList(RelaxableRule.FORMALITY, null, RelaxableRule.WARMTH,
                RelaxableRule.FORMALITY))).isEqualTo(List.of(RelaxableRule.FORMALITY, RelaxableRule.WARMTH));
        assertThat(RelaxableRule.cleaned(null)).isEmpty();
    }

    private StructuredPromptQuery structured(String extra) {
        return mapper.readValue("{" + BLUEPRINTS + ", " + extra + "}", StructuredPromptQuery.class);
    }
}
