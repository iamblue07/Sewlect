package com.sewlect.outfit.rules;

import java.util.List;
import java.util.UUID;

public record RuleViolation(
        OutfitRuleId ruleId,
        List<UUID> productIds
) {

    public RuleViolation {
        productIds = List.copyOf(productIds);
    }
}
