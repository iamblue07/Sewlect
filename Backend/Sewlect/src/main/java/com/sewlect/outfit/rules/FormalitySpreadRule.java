package com.sewlect.outfit.rules;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentRole;

import java.util.Arrays;
import java.util.IntSummaryStatistics;
import java.util.List;
import java.util.UUID;

final class FormalitySpreadRule implements OutfitRule {

    private static final int MAX_STEPS_APART = 1;

    @Override
    public OutfitRuleId id() {
        return OutfitRuleId.FORMALITY_SPREAD;
    }

    @Override
    public List<UUID> offenders(OutfitPieces outfit) {
        IntSummaryStatistics steps = steps(outfit);
        if (steps.getCount() == 0 || steps.getMax() - steps.getMin() <= MAX_STEPS_APART) {
            return List.of();
        }
        List<Product> extremes = outfit.clothingAndFootwear()
                .filter(piece -> piece.getFormalityLevel() != null)
                .filter(piece -> piece.getFormalityLevel().ordinal() == steps.getMin()
                        || piece.getFormalityLevel().ordinal() == steps.getMax())
                .toList();
        return OutfitPieces.ids(extremes);
    }

    @Override
    public void restrict(GarmentRole role, OutfitPieces chosen, SlotConstraints.Builder slot) {
        if (!OutfitPieces.isClothingOrFootwear(role)) {
            return;
        }
        IntSummaryStatistics steps = steps(chosen);
        if (steps.getCount() == 0) {
            return;
        }
        FormalityLevel[] allowed = Arrays.stream(FormalityLevel.values())
                .filter(level -> level.ordinal() >= steps.getMax() - MAX_STEPS_APART
                        && level.ordinal() <= steps.getMin() + MAX_STEPS_APART)
                .toArray(FormalityLevel[]::new);
        slot.only(WearAttribute.FORMALITY_LEVEL, allowed);
    }

    private static IntSummaryStatistics steps(OutfitPieces outfit) {
        return outfit.clothingAndFootwear()
                .map(Product::getFormalityLevel)
                .filter(level -> level != null)
                .mapToInt(Enum::ordinal)
                .summaryStatistics();
    }
}
