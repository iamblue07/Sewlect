package com.sewlect.outfit.rules;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.Warmth;
import org.jspecify.annotations.Nullable;

import java.util.Arrays;
import java.util.Collection;
import java.util.EnumSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.function.Predicate;
import java.util.stream.Stream;

final class OutfitPieces {

    private static final Set<GarmentRole> CLOTHING = EnumSet.of(GarmentRole.TOP, GarmentRole.BOTTOM,
            GarmentRole.FULL_BODY, GarmentRole.OUTERWEAR);

    private final List<Product> pieces;

    OutfitPieces(List<Product> pieces) {
        this.pieces = List.copyOf(pieces);
    }

    static boolean isClothing(GarmentRole role) {
        return CLOTHING.contains(role);
    }

    static boolean isClothingOrFootwear(GarmentRole role) {
        return isClothing(role) || role == GarmentRole.FOOTWEAR;
    }

    static @Nullable Warmth warmth(Product product) {
        Warmth warmth = product.getWarmth();
        return warmth == Warmth.ANY ? null : warmth;
    }

    Stream<Product> all() {
        return pieces.stream();
    }

    Stream<Product> withRole(GarmentRole... roles) {
        Set<GarmentRole> wanted = EnumSet.copyOf(Arrays.asList(roles));
        return pieces.stream().filter(piece -> wanted.contains(piece.getGarmentRole()));
    }

    boolean has(GarmentRole role) {
        return pieces.stream().anyMatch(piece -> piece.getGarmentRole() == role);
    }

    boolean any(GarmentRole role, Predicate<Product> condition) {
        return withRole(role).anyMatch(condition);
    }

    Stream<Product> clothing() {
        return pieces.stream().filter(piece -> isClothing(piece.getGarmentRole()));
    }

    Stream<Product> clothingAndFootwear() {
        return pieces.stream().filter(piece -> isClothingOrFootwear(piece.getGarmentRole()));
    }

    @SafeVarargs
    static List<UUID> ids(Collection<Product>... groups) {
        Set<UUID> ids = new LinkedHashSet<>();
        for (Collection<Product> group : groups) {
            group.forEach(piece -> ids.add(piece.getId()));
        }
        return List.copyOf(ids);
    }
}
