package com.sewlect.outfit.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.exception.BadRequestException;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.LayerType;
import com.sewlect.common.taxonomy.enums.PatternLevel;
import com.sewlect.outfit.domain.CompatibilityScoreBreakdown;
import com.sewlect.outfit.properties.OutfitScoreProperties;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.assertj.core.api.Assertions.within;

class OutfitCompatibilityScorerTest {

    private static final float[] X = {1f, 0f, 0f};
    private static final float[] Y = {0f, 1f, 0f};
    private static final float[] Z = {0f, 0f, 1f};

    private OutfitCompatibilityScorer scorer;

    @BeforeEach
    void setUp() {
        scorer = new OutfitCompatibilityScorer(new OutfitScoreProperties(
                new OutfitScoreProperties.Weights(0.45, 0.20, 0.15, 0.10, 0.10), 0.92, 0.6));
    }

    @Test
    void scoreVersion_isTwo() {
        assertThat(OutfitCompatibilityScorer.SCORE_VERSION).isEqualTo((short) 2);
    }

    @Test
    void score_fewerThanTwoProducts_isRejected() {
        assertThatThrownBy(() -> scorer.score(List.of(piece(GarmentRole.TOP).build())))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("at least 2 products");
    }

    @ParameterizedTest(name = "{0} + {1} -> {2}")
    @CsvSource({
            "red, maroon, 1.0000",
            "Navy Blue, red, 0.9000",
            "red, green, 0.5000",
            "Fluorescent Green, emerald, 1.0000",
            "multi, multi, 1.0000",
            "multi, lime, 0.5000",
            "multi, black, 0.9000"
    })
    void color_scoresEachPairByFamily(String first, String second, String expected) {
        CompatibilityScoreBreakdown breakdown = scorer.score(List.of(
                piece(GarmentRole.TOP).primaryColor(first).build(),
                piece(GarmentRole.BOTTOM).primaryColor(second).build()));

        assertThat(breakdown.colorScore()).isEqualByComparingTo(expected);
    }

    @Test
    void color_isTheAverageOverEveryPair() {
        CompatibilityScoreBreakdown breakdown = scorer.score(List.of(
                piece(GarmentRole.TOP).primaryColor("red").build(),
                piece(GarmentRole.BOTTOM).primaryColor("green").build(),
                piece(GarmentRole.FOOTWEAR).primaryColor("black").build()));

        assertThat(breakdown.colorScore()).isEqualByComparingTo("0.7667");
    }

    @Test
    void formality_dropsAThirdPerStepBetweenTheLeastAndMostFormalClothing() {
        assertThat(formalityOf(FormalityLevel.CASUAL, FormalityLevel.CASUAL)).isEqualByComparingTo("1.0000");
        assertThat(formalityOf(FormalityLevel.CASUAL, FormalityLevel.SMART)).isEqualByComparingTo("0.6667");
        assertThat(formalityOf(FormalityLevel.ACTIVE, FormalityLevel.FORMAL)).isEqualByComparingTo("0.0000");
    }

    @Test
    void formality_ignoresAccessoriesAndPiecesWithoutALevel() {
        CompatibilityScoreBreakdown breakdown = scorer.score(List.of(
                piece(GarmentRole.TOP).formalityLevel(FormalityLevel.SMART).build(),
                piece(GarmentRole.BOTTOM).build(),
                piece(GarmentRole.ACCESSORY).formalityLevel(FormalityLevel.ACTIVE).build()));

        assertThat(breakdown.formalityScore()).isEqualByComparingTo("1.0000");
    }

    @ParameterizedTest(name = "{0}, {1}, {2} -> {3}")
    @CsvSource({
            "PLAIN, PLAIN, PLAIN, 1.0000",
            "BOLD, PLAIN, PLAIN, 1.0000",
            "SUBTLE, SUBTLE, PLAIN, 0.8500",
            "BOLD, SUBTLE, PLAIN, 0.7000",
            "SUBTLE, SUBTLE, SUBTLE, 0.6000",
            "BOLD, BOLD, PLAIN, 0.6000"
    })
    void pattern_rewardsOneStatementPiece(PatternLevel first, PatternLevel second, PatternLevel third,
                                          String expected) {
        CompatibilityScoreBreakdown breakdown = scorer.score(List.of(
                piece(GarmentRole.TOP).patternLevel(first).build(),
                piece(GarmentRole.BOTTOM).patternLevel(second).build(),
                piece(GarmentRole.FOOTWEAR).patternLevel(third).build()));

        assertThat(breakdown.patternScore()).isEqualByComparingTo(expected);
    }

    @ParameterizedTest(name = "{0} under {1} -> {2}")
    @CsvSource(nullValues = "NULL", value = {
            "UNDERLAYER, OPEN, 1.0000",
            "COLLARED, COAT, 1.0000",
            "BULKY, COAT, 1.0000",
            "BULKY, OPEN, 0.8500",
            "UNDERLAYER, HOODED, 0.8500",
            "NULL, COAT, 1.0000",
            "BULKY, NULL, 1.0000"
    })
    void layering_rewardsClassicCombinations(LayerType top, LayerType outer, String expected) {
        CompatibilityScoreBreakdown breakdown = scorer.score(List.of(
                piece(GarmentRole.TOP).layerType(top).build(),
                piece(GarmentRole.OUTERWEAR).layerType(outer).build()));

        assertThat(breakdown.layeringScore()).isEqualByComparingTo(expected);
    }

    @Test
    void layering_withoutOuterwearIsPerfect_andOuterwearOverADressIsAllowed() {
        assertThat(scorer.score(List.of(piece(GarmentRole.TOP).build(), piece(GarmentRole.BOTTOM).build()))
                .layeringScore()).isEqualByComparingTo("1.0000");
        assertThat(scorer.score(List.of(piece(GarmentRole.FULL_BODY).build(),
                piece(GarmentRole.OUTERWEAR).layerType(LayerType.OPEN).build()))
                .layeringScore()).isEqualByComparingTo("0.8500");
    }

    @Test
    void embedding_mapsCosineSimilarityOntoZeroToOne() {
        CompatibilityScoreBreakdown orthogonal = scorer.score(List.of(
                piece(GarmentRole.TOP).textEmbedding(X).build(), piece(GarmentRole.BOTTOM).textEmbedding(Y).build()));
        CompatibilityScoreBreakdown opposite = scorer.score(List.of(
                piece(GarmentRole.TOP).textEmbedding(X).build(),
                piece(GarmentRole.BOTTOM).textEmbedding(new float[]{-1f, 0f, 0f}).build()));

        assertThat(orthogonal.embeddingScore()).isEqualByComparingTo("0.5000");
        assertThat(opposite.embeddingScore()).isEqualByComparingTo("0.0000");
    }

    @Test
    void embedding_nearDuplicatePairsArePenalised() {
        float[] almostX = normalised(1f, 0.2f, 0f);
        CompatibilityScoreBreakdown duplicate = scorer.score(List.of(
                piece(GarmentRole.TOP).textEmbedding(X).build(), piece(GarmentRole.BOTTOM).textEmbedding(X).build()));
        CompatibilityScoreBreakdown close = scorer.score(List.of(
                piece(GarmentRole.TOP).textEmbedding(X).build(),
                piece(GarmentRole.BOTTOM).textEmbedding(almostX).build()));

        assertThat(duplicate.embeddingScore()).isEqualByComparingTo("0.6000");
        double closeSimilarity = scorer.similarity(X, almostX);
        assertThat(closeSimilarity).isGreaterThan(0.92);
        assertThat(close.embeddingScore().doubleValue())
                .isCloseTo((closeSimilarity + 1) / 2 * 0.6, within(0.0001));
    }

    @Test
    void finalScore_weighsTheEmbeddingAgainstTheStructuredParts() {
        List<Product> outfit = List.of(
                piece(GarmentRole.TOP).primaryColor("red").formalityLevel(FormalityLevel.CASUAL)
                        .patternLevel(PatternLevel.BOLD).layerType(LayerType.BULKY).textEmbedding(X).build(),
                piece(GarmentRole.BOTTOM).primaryColor("green").formalityLevel(FormalityLevel.SMART)
                        .patternLevel(PatternLevel.SUBTLE).textEmbedding(Y).build(),
                piece(GarmentRole.OUTERWEAR).primaryColor("black").layerType(LayerType.OPEN).textEmbedding(Z)
                        .build());

        CompatibilityScoreBreakdown breakdown = scorer.score(outfit);

        double color = (0.5 + 0.9 + 0.9) / 3;
        double formality = 1 - 1.0 / 3;
        double structuredWeighted = 0.20 * color + 0.15 * formality + 0.10 * 0.7 + 0.10 * 0.85;
        assertThat(breakdown.structuredScore().doubleValue()).isCloseTo(structuredWeighted / 0.55, within(0.0001));
        assertThat(breakdown.finalScore().doubleValue())
                .isCloseTo(0.45 * 0.5 + structuredWeighted, within(0.0001));
        assertThat(scorer.finalScore(outfit)).isCloseTo(breakdown.finalScore().doubleValue(), within(0.0001));
    }

    @Test
    void score_roundsEveryPartToFourPlaces() {
        CompatibilityScoreBreakdown breakdown = scorer.score(List.of(
                piece(GarmentRole.TOP).formalityLevel(FormalityLevel.CASUAL).build(),
                piece(GarmentRole.BOTTOM).formalityLevel(FormalityLevel.SMART).build()));

        assertThat(breakdown.formalityScore().scale()).isEqualTo(4);
        assertThat(breakdown.finalScore().scale()).isEqualTo(4);
        assertThat(breakdown.finalScore()).isBetween(BigDecimal.ZERO, BigDecimal.ONE);
    }

    @Test
    void structured_withAllStructuredWeightsAtZero_isPerfect() {
        OutfitCompatibilityScorer embeddingOnly = new OutfitCompatibilityScorer(new OutfitScoreProperties(
                new OutfitScoreProperties.Weights(1.0, 0, 0, 0, 0), 0.92, 0.6));

        CompatibilityScoreBreakdown breakdown = embeddingOnly.score(List.of(
                piece(GarmentRole.TOP).textEmbedding(X).build(), piece(GarmentRole.BOTTOM).textEmbedding(Y).build()));

        assertThat(breakdown.structuredScore()).isEqualByComparingTo("1.0000");
        assertThat(breakdown.finalScore()).isEqualByComparingTo("0.5000");
    }

    private BigDecimal formalityOf(FormalityLevel first, FormalityLevel second) {
        return scorer.score(List.of(piece(GarmentRole.TOP).formalityLevel(first).build(),
                piece(GarmentRole.BOTTOM).formalityLevel(second).build())).formalityScore();
    }

    private static float[] normalised(float... values) {
        double length = 0;
        for (float value : values) {
            length += value * value;
        }
        float[] unit = new float[values.length];
        for (int i = 0; i < values.length; i++) {
            unit[i] = (float) (values[i] / Math.sqrt(length));
        }
        return unit;
    }

    private static Product.ProductBuilder piece(GarmentRole role) {
        return Product.builder()
                .id(UUID.randomUUID())
                .garmentRole(role)
                .primaryColor("black")
                .textEmbedding(X);
    }
}
