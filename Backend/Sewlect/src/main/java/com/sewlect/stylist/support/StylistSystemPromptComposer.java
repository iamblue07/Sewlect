package com.sewlect.stylist.support;

import com.sewlect.common.ai.enums.PromptName;
import com.sewlect.common.ai.support.PromptTemplates;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.stylist.domain.StylistPromptContext;
import com.sewlect.stylist.properties.StylistGuardrailProperties;
import lombok.AllArgsConstructor;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@Component
@AllArgsConstructor
@EnableConfigurationProperties(StylistGuardrailProperties.class)
public class StylistSystemPromptComposer {

    private final StylistGuardrailProperties guardrailProperties;
    private final PromptTemplates promptTemplates;

    public String compose(StylistPromptContext context, boolean proposalRequested, String canary) {
        String prompt = promptTemplates.render(PromptName.STYLIST_SYSTEM, variables(context, canary));
        return proposalRequested
                ? prompt + promptTemplates.render(PromptName.STYLIST_PROPOSAL_REQUEST)
                : prompt;
    }

    private Map<String, Object> variables(StylistPromptContext context, String canary) {
        Map<String, Object> variables = new HashMap<>();
        variables.put("canary", canary);
        variables.put("maxTitleLength", guardrailProperties.maxTitleLength());
        variables.put("maxSummaryLength", guardrailProperties.maxSummaryLength());
        variables.put("maxSearchPromptLength", guardrailProperties.maxSearchPromptLength());
        variables.put("maxReplyLength", guardrailProperties.maxReplyLength());
        variables.put("outfitRules", promptTemplates.render(PromptName.OUTFIT_RULES));
        variables.put("sex", context.sex() == null ? "not set" : context.sex().name().toLowerCase(Locale.ROOT));
        variables.put("budget", budgetLine(context));
        variables.put("styles", context.styleTags().isEmpty() ? "none set" : String.join(", ", context.styleTags()));
        variables.put("catalog", catalogLines(context));
        variables.put("occasions", String.join(", ", context.occasions()));
        return variables;
    }

    private String budgetLine(StylistPromptContext context) {
        return context.budget() == null
                ? "not set"
                : promptTemplates.renderSection(PromptName.STYLIST_PROFILE_BUDGET, "set",
                        Map.of("budget", context.budget().toPlainString()));
    }

    private String catalogLines(StylistPromptContext context) {
        StringBuilder lines = new StringBuilder();
        for (Map.Entry<GarmentRole, List<String>> entry : context.articleTypesByRole().entrySet()) {
            lines.append("- ").append(entry.getKey().name()).append(": ")
                    .append(String.join(", ", entry.getValue())).append('\n');
        }
        return lines.toString();
    }
}
