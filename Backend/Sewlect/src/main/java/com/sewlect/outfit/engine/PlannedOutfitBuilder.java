package com.sewlect.outfit.engine;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.taxonomy.enums.GarmentRole;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.EnumSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;

final class PlannedOutfitBuilder implements OutfitBuilder {

    private static final List<GarmentRole> SLOT_ORDER = List.of(GarmentRole.TOP, GarmentRole.FULL_BODY,
            GarmentRole.BOTTOM, GarmentRole.FOOTWEAR, GarmentRole.OUTERWEAR, GarmentRole.ACCESSORY);
    private static final Set<GarmentRole> OPTIONAL_SLOTS = EnumSet.of(GarmentRole.OUTERWEAR, GarmentRole.ACCESSORY);

    private final List<PlannedSlot> slots;
    private final SlotPicker picker;
    private final double descriptionWeight;

    PlannedOutfitBuilder(List<PlannedSlot> plan, SlotPicker picker, double descriptionWeight) {
        this.slots = plan.stream().sorted(Comparator.comparingInt(slot -> SLOT_ORDER.indexOf(slot.role()))).toList();
        this.picker = picker;
        this.descriptionWeight = descriptionWeight;
    }

    @Override
    public Optional<List<Product>> buildOne() {
        List<Product> chosen = new ArrayList<>();
        for (PlannedSlot slot : slots) {
            float[] reference = chosen.isEmpty()
                    ? slot.description()
                    : ReferenceVectors.blend(slot.description(), ReferenceVectors.centroid(chosen), descriptionWeight);
            Optional<Product> picked = picker.pick(slot.role(), chosen, reference);
            if (picked.isPresent()) {
                chosen.add(picked.get());
            } else if (!OPTIONAL_SLOTS.contains(slot.role())) {
                return Optional.empty();
            }
        }
        return Optional.of(List.copyOf(chosen));
    }
}
