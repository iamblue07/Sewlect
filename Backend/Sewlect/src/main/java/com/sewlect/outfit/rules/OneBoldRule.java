package com.sewlect.outfit.rules;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.PatternLevel;

import java.util.List;
import java.util.UUID;

final class OneBoldRule implements OutfitRule {

    @Override
    public OutfitRuleId id() {
        return OutfitRuleId.ONE_BOLD;
    }

    @Override
    public List<UUID> offenders(OutfitPieces outfit) {
        List<Product> bold = outfit.all().filter(OneBoldRule::bold).toList();
        return bold.size() > 1 ? OutfitPieces.ids(bold) : List.of();
    }

    @Override
    public void restrict(GarmentRole role, OutfitPieces chosen, SlotConstraints.Builder slot) {
        if (chosen.all().anyMatch(OneBoldRule::bold)) {
            slot.exclude(WearAttribute.PATTERN_LEVEL, PatternLevel.BOLD);
        }
    }

    private static boolean bold(Product piece) {
        return piece.getPatternLevel() == PatternLevel.BOLD;
    }
}
