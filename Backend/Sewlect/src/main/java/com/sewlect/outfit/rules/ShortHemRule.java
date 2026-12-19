package com.sewlect.outfit.rules;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.GarmentLength;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.LayerType;
import com.sewlect.common.taxonomy.enums.Warmth;

import java.util.List;
import java.util.UUID;

final class ShortHemRule implements OutfitRule {

    @Override
    public OutfitRuleId id() {
        return OutfitRuleId.SHORT_HEM;
    }

    @Override
    public List<UUID> offenders(OutfitPieces outfit) {
        List<Product> shortPieces = shortPieces(outfit);
        if (shortPieces.isEmpty()) {
            return List.of();
        }
        List<Product> conflicting = outfit.all().filter(ShortHemRule::conflictsWithAShortHem).toList();
        return conflicting.isEmpty() ? List.of() : OutfitPieces.ids(shortPieces, conflicting);
    }

    @Override
    public void restrict(GarmentRole role, OutfitPieces chosen, SlotConstraints.Builder slot) {
        if (!shortPieces(chosen).isEmpty()) {
            slot.exclude(WearAttribute.WARMTH, Warmth.HEAVY);
            if (role == GarmentRole.OUTERWEAR) {
                slot.only(WearAttribute.LAYER_TYPE, LayerType.OPEN).only(WearAttribute.WARMTH, Warmth.LIGHT);
            }
        }
        if (role == GarmentRole.BOTTOM || role == GarmentRole.FULL_BODY) {
            if (chosen.all().anyMatch(ShortHemRule::conflictsWithAShortHem)) {
                slot.exclude(WearAttribute.GARMENT_LENGTH, GarmentLength.SHORT);
            } else {
                slot.excludeTogether(WearAttribute.GARMENT_LENGTH, GarmentLength.SHORT, WearAttribute.WARMTH,
                        Warmth.HEAVY);
            }
        }
    }

    private static List<Product> shortPieces(OutfitPieces outfit) {
        return outfit.withRole(GarmentRole.BOTTOM, GarmentRole.FULL_BODY)
                .filter(piece -> piece.getGarmentLength() == GarmentLength.SHORT)
                .toList();
    }

    private static boolean conflictsWithAShortHem(Product piece) {
        if (OutfitPieces.warmth(piece) == Warmth.HEAVY) {
            return true;
        }
        if (piece.getGarmentRole() != GarmentRole.OUTERWEAR) {
            return false;
        }
        LayerType layer = piece.getLayerType();
        Warmth warmth = OutfitPieces.warmth(piece);
        return (layer != null && layer != LayerType.OPEN) || (warmth != null && warmth != Warmth.LIGHT);
    }
}
