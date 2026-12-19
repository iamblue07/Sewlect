package com.sewlect.outfit.rules;

import com.sewlect.outfit.enums.RelaxableRule;
import org.jspecify.annotations.Nullable;

import java.util.Set;

public enum OutfitRuleId {
    WARMTH_SPREAD(RelaxableRule.WARMTH),
    SHORT_HEM(RelaxableRule.WARMTH),
    HOOD_OVER(null),
    BULKY_UNDER(null),
    VEST_OVER_DRESS(null),
    DRAPED_ETHNIC(null),
    TRADITION(null),
    FORMALITY_SPREAD(RelaxableRule.FORMALITY),
    ONE_BOLD(null);

    private final @Nullable RelaxableRule relaxableBy;

    OutfitRuleId(@Nullable RelaxableRule relaxableBy) {
        this.relaxableBy = relaxableBy;
    }

    public boolean relaxedBy(Set<RelaxableRule> relaxed) {
        return relaxableBy != null && relaxed.contains(relaxableBy);
    }
}
