package com.sewlect.outfit.rules;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.LayerType;

import java.util.List;
import java.util.UUID;
import java.util.stream.Stream;

final class HoodOverRule implements OutfitRule {

    @Override
    public OutfitRuleId id() {
        return OutfitRuleId.HOOD_OVER;
    }

    @Override
    public List<UUID> offenders(OutfitPieces outfit) {
        List<Product> hooded = outfit.withRole(GarmentRole.OUTERWEAR).filter(HoodOverRule::hooded).toList();
        if (hooded.isEmpty()) {
            return List.of();
        }
        List<Product> underneath = Stream.concat(outfit.withRole(GarmentRole.FULL_BODY),
                outfit.withRole(GarmentRole.TOP).filter(HoodOverRule::notAnUnderlayer)).toList();
        return underneath.isEmpty() ? List.of() : OutfitPieces.ids(hooded, underneath);
    }

    @Override
    public void restrict(GarmentRole role, OutfitPieces chosen, SlotConstraints.Builder slot) {
        boolean hoodChosen = chosen.any(GarmentRole.OUTERWEAR, HoodOverRule::hooded);
        switch (role) {
            case OUTERWEAR -> {
                if (chosen.has(GarmentRole.FULL_BODY) || chosen.any(GarmentRole.TOP, HoodOverRule::notAnUnderlayer)) {
                    slot.exclude(WearAttribute.LAYER_TYPE, LayerType.HOODED);
                }
            }
            case TOP -> {
                if (hoodChosen) {
                    slot.only(WearAttribute.LAYER_TYPE, LayerType.UNDERLAYER);
                }
            }
            case FULL_BODY -> {
                if (hoodChosen) {
                    slot.block();
                }
            }
            default -> {
            }
        }
    }

    private static boolean hooded(Product piece) {
        return piece.getLayerType() == LayerType.HOODED;
    }

    private static boolean notAnUnderlayer(Product top) {
        return top.getLayerType() != null && top.getLayerType() != LayerType.UNDERLAYER;
    }
}
