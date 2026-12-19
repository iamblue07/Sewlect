package com.sewlect.outfit.engine;

import com.sewlect.catalog.entity.Product;

record ScoredCandidate(
        Product product,
        double score
) {
}
