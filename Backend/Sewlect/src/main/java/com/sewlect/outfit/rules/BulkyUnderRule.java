package com.sewlect.outfit.rules;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.LayerType;

import java.util.List;
import java.util.UUID;

final class BulkyUnderRule implements OutfitRule {

    @Override
    public OutfitRuleId id() {
        return OutfitRuleId.BULKY_UNDER;
    }

    @Override
    public List<UUID> offenders(OutfitPieces outfit) {
        List<Product> bulky = outfit.withRole(GarmentRole.TOP).filter(BulkyUnderRule::bulky).toList();
        List<Product> tooClose = outfit.withRole(GarmentRole.OUTERWEAR).filter(BulkyUnderRule::tooClose).toList();
        return bulky.isEmpty() || tooClose.isEmpty() ? List.of() : OutfitPieces.ids(bulky, tooClose);
    }

    @Override
    public void restrict(GarmentRole role, OutfitPieces chosen, SlotConstraints.Builder slot) {
        if (role == GarmentRole.OUTERWEAR && chosen.any(GarmentRole.TOP, BulkyUnderRule::bulky)) {
            slot.only(WearAttribute.LAYER_TYPE, LayerType.OPEN, LayerType.COAT);
        }
        if (role == GarmentRole.TOP && chosen.any(GarmentRole.OUTERWEAR, BulkyUnderRule::tooClose)) {
            slot.exclude(WearAttribute.LAYER_TYPE, LayerType.BULKY);
        }
    }

    private static boolean bulky(Product top) {
        return top.getLayerType() == LayerType.BULKY;
    }

    private static boolean tooClose(Product outerwear) {
        LayerType layer = outerwear.getLayerType();
        return layer != null && layer != LayerType.OPEN && layer != LayerType.COAT;
    }
}
