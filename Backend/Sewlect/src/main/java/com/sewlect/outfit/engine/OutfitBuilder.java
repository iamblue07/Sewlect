package com.sewlect.outfit.engine;

import com.sewlect.catalog.entity.Product;

import java.util.List;
import java.util.Optional;

interface OutfitBuilder {

    Optional<List<Product>> buildOne();

    default boolean exhausted() {
        return false;
    }
}
