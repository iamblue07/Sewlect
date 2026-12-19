package com.sewlect.outfit.rules;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.outfit.enums.RelaxableRule;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.UUID;

@Component
public class OutfitRules {

    private static final List<OutfitRule> RULES = List.of(new WarmthSpreadRule(), new ShortHemRule(),
            new HoodOverRule(), new BulkyUnderRule(), new VestOverDressRule(), new DrapedEthnicRule(),
            new TraditionRule(), new FormalitySpreadRule(), new OneBoldRule());

    public List<RuleViolation> check(List<Product> products, Set<RelaxableRule> relaxed) {
        OutfitPieces outfit = new OutfitPieces(products);
        List<RuleViolation> violations = new ArrayList<>();
        for (OutfitRule rule : RULES) {
            if (rule.id().relaxedBy(relaxed)) {
                continue;
            }
            List<UUID> offenders = rule.offenders(outfit);
            if (!offenders.isEmpty()) {
                violations.add(new RuleViolation(rule.id(), offenders));
            }
        }
        return List.copyOf(violations);
    }

    public boolean passes(List<Product> products, Set<RelaxableRule> relaxed) {
        return check(products, relaxed).isEmpty();
    }

    public SlotConstraints allowedFor(GarmentRole role, List<Product> chosen, Set<RelaxableRule> relaxed) {
        OutfitPieces pieces = new OutfitPieces(chosen);
        SlotConstraints.Builder slot = SlotConstraints.builder(role);
        for (OutfitRule rule : RULES) {
            if (!rule.id().relaxedBy(relaxed)) {
                rule.restrict(role, pieces, slot);
            }
        }
        return slot.build();
    }
}
