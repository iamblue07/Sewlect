package com.sewlect.outfit.rules;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.Warmth;

import java.util.List;
import java.util.UUID;

final class WarmthSpreadRule implements OutfitRule {

    @Override
    public OutfitRuleId id() {
        return OutfitRuleId.WARMTH_SPREAD;
    }

    @Override
    public List<UUID> offenders(OutfitPieces outfit) {
        List<Product> light = outfit.clothingAndFootwear().filter(piece -> OutfitPieces.warmth(piece) == Warmth.LIGHT)
                .toList();
        List<Product> heavy = outfit.clothingAndFootwear().filter(piece -> OutfitPieces.warmth(piece) == Warmth.HEAVY)
                .toList();
        return light.isEmpty() || heavy.isEmpty() ? List.of() : OutfitPieces.ids(light, heavy);
    }

    @Override
    public void restrict(GarmentRole role, OutfitPieces chosen, SlotConstraints.Builder slot) {
        if (!OutfitPieces.isClothingOrFootwear(role)) {
            return;
        }
        if (chosen.clothingAndFootwear().anyMatch(piece -> OutfitPieces.warmth(piece) == Warmth.HEAVY)) {
            slot.exclude(WearAttribute.WARMTH, Warmth.LIGHT);
        }
        if (chosen.clothingAndFootwear().anyMatch(piece -> OutfitPieces.warmth(piece) == Warmth.LIGHT)) {
            slot.exclude(WearAttribute.WARMTH, Warmth.HEAVY);
        }
    }
}
