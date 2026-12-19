package com.sewlect.outfit.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.exception.BadRequestException;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.LayerType;
import com.sewlect.common.taxonomy.enums.PatternLevel;
import com.sewlect.outfit.domain.CompatibilityScoreBreakdown;
import com.sewlect.outfit.properties.OutfitScoreProperties;
import com.sewlect.outfit.support.ColorFamily;
import lombok.AllArgsConstructor;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.IntSummaryStatistics;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.function.ToDoubleBiFunction;

@Service
@AllArgsConstructor
@EnableConfigurationProperties(OutfitScoreProperties.class)
public class OutfitCompatibilityScorer {

    public static final short SCORE_VERSION = 2;

    private static final int SCALE = 4;
    private static final double FORMALITY_STEPS = FormalityLevel.values().length - 1;

    private static final double COLOR_SAME_FAMILY = 1.0;
    private static final double COLOR_EITHER_NEUTRAL = 0.9;
    private static final double COLOR_OTHERWISE = 0.5;

    private static final double PATTERN_CALM = 1.0;
    private static final double PATTERN_TWO_SUBTLE = 0.85;
    private static final double PATTERN_BOLD_WITH_SUBTLE = 0.7;
    private static final double PATTERN_BUSY = 0.6;

    private static final double LAYERING_CLASSIC = 1.0;
    private static final double LAYERING_ALLOWED = 0.85;
    private static final Map<LayerType, Set<LayerType>> CLASSIC_LAYERS = Map.of(
            LayerType.UNDERLAYER, Set.of(LayerType.OPEN, LayerType.COAT),
            LayerType.COLLARED, Set.of(LayerType.OPEN, LayerType.COAT),
            LayerType.BULKY, Set.of(LayerType.COAT));

    private final OutfitScoreProperties properties;

    public CompatibilityScoreBreakdown score(List<Product> products) {
        Components components = components(products);
        return new CompatibilityScoreBreakdown(decimal(components.color()), decimal(components.formality()),
                decimal(components.pattern()), decimal(components.layering()), decimal(components.structured()),
                decimal(components.embedding()), decimal(components.finalScore()));
    }

    public double finalScore(List<Product> products) {
        return components(products).finalScore();
    }

    private Components components(List<Product> products) {
        if (products.size() < 2) {
            throw new BadRequestException(
                    "An outfit compatibility score requires at least 2 products, got " + products.size());
        }
        OutfitScoreProperties.Weights weights = properties.weights();
        double color = pairwiseAverage(products, OutfitCompatibilityScorer::colorPair);
        double formality = formality(products);
        double pattern = pattern(products);
        double layering = layering(products);
        double embedding = pairwiseAverage(products, this::embeddingPair);
        double structuredWeighted = weights.color() * color + weights.formality() * formality
                + weights.pattern() * pattern + weights.layering() * layering;
        double structured = weights.structured() > 0 ? structuredWeighted / weights.structured() : 1.0;
        double finalScore = Math.clamp(weights.embedding() * embedding + structuredWeighted, 0.0, 1.0);
        return new Components(color, formality, pattern, layering, structured, embedding, finalScore);
    }

    public double similarity(float[] a, float[] b) {
        double sum = 0.0;
        for (int i = 0; i < a.length; i++) {
            sum += (double) a[i] * b[i];
        }
        return sum;
    }

    private double embeddingPair(Product a, Product b) {
        double similarity = similarity(a.getTextEmbedding(), b.getTextEmbedding());
        double score = (similarity + 1.0) / 2.0;
        return similarity >= properties.duplicateSimilarity() ? score * properties.duplicateFactor() : score;
    }

    private static double colorPair(Product a, Product b) {
        ColorFamily.Classification first = ColorFamily.classify(a.getPrimaryColor());
        ColorFamily.Classification second = ColorFamily.classify(b.getPrimaryColor());
        if (first.sameFamilyAs(second)) {
            return COLOR_SAME_FAMILY;
        }
        return first.isNeutral() || second.isNeutral() ? COLOR_EITHER_NEUTRAL : COLOR_OTHERWISE;
    }

    private static double formality(List<Product> products) {
        IntSummaryStatistics steps = products.stream()
                .filter(product -> product.getGarmentRole() != GarmentRole.ACCESSORY)
                .map(Product::getFormalityLevel)
                .filter(level -> level != null)
                .mapToInt(Enum::ordinal)
                .summaryStatistics();
        return steps.getCount() == 0 ? 1.0 : 1.0 - (steps.getMax() - steps.getMin()) / FORMALITY_STEPS;
    }

    private static double pattern(List<Product> products) {
        long bold = products.stream().filter(product -> product.getPatternLevel() == PatternLevel.BOLD).count();
        long subtle = products.stream().filter(product -> product.getPatternLevel() == PatternLevel.SUBTLE).count();
        if (bold + subtle <= 1) {
            return PATTERN_CALM;
        }
        if (bold == 0 && subtle == 2) {
            return PATTERN_TWO_SUBTLE;
        }
        return bold == 1 ? PATTERN_BOLD_WITH_SUBTLE : PATTERN_BUSY;
    }

    private static double layering(List<Product> products) {
        Optional<Product> outerwear = firstWithRole(products, GarmentRole.OUTERWEAR);
        if (outerwear.isEmpty() || outerwear.get().getLayerType() == null) {
            return LAYERING_CLASSIC;
        }
        Optional<Product> top = firstWithRole(products, GarmentRole.TOP);
        if (top.isEmpty()) {
            return LAYERING_ALLOWED;
        }
        LayerType under = top.get().getLayerType();
        if (under == null) {
            return LAYERING_CLASSIC;
        }
        return CLASSIC_LAYERS.getOrDefault(under, Set.of()).contains(outerwear.get().getLayerType())
                ? LAYERING_CLASSIC
                : LAYERING_ALLOWED;
    }

    private static Optional<Product> firstWithRole(List<Product> products, GarmentRole role) {
        return products.stream().filter(product -> product.getGarmentRole() == role).findFirst();
    }

    private static double pairwiseAverage(List<Product> products, ToDoubleBiFunction<Product, Product> pairScore) {
        double sum = 0.0;
        int pairs = 0;
        for (int i = 0; i < products.size(); i++) {
            for (int j = i + 1; j < products.size(); j++) {
                sum += pairScore.applyAsDouble(products.get(i), products.get(j));
                pairs++;
            }
        }
        return sum / pairs;
    }

    private static BigDecimal decimal(double value) {
        return BigDecimal.valueOf(value).setScale(SCALE, RoundingMode.HALF_UP);
    }

    private record Components(double color, double formality, double pattern, double layering, double structured,
                              double embedding, double finalScore) {
    }
}
