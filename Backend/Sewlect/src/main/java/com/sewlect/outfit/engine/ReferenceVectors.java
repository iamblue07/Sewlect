package com.sewlect.outfit.engine;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.ai.support.EmbeddingVectorCentroid;

import java.util.List;

final class ReferenceVectors {

    private ReferenceVectors() {
    }

    static float[] centroid(List<Product> products) {
        return EmbeddingVectorCentroid.compute(products.stream().map(Product::getTextEmbedding).toList());
    }

    static float[] blend(float[] description, float[] centroid, double descriptionWeight) {
        float[] blended = new float[description.length];
        double norm = 0.0;
        for (int i = 0; i < description.length; i++) {
            blended[i] = (float) (descriptionWeight * description[i] + (1.0 - descriptionWeight) * centroid[i]);
            norm += (double) blended[i] * blended[i];
        }
        if (norm == 0.0) {
            return blended;
        }
        double length = Math.sqrt(norm);
        for (int i = 0; i < blended.length; i++) {
            blended[i] = (float) (blended[i] / length);
        }
        return blended;
    }
}
