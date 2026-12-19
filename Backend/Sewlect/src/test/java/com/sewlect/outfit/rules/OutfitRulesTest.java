package com.sewlect.outfit.rules;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentLength;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.LayerType;
import com.sewlect.common.taxonomy.enums.PatternLevel;
import com.sewlect.common.taxonomy.enums.Tradition;
import com.sewlect.common.taxonomy.enums.Warmth;
import com.sewlect.outfit.enums.RelaxableRule;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.util.EnumSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class OutfitRulesTest {

    private OutfitRules rules;

    @BeforeEach
    void setUp() {
        rules = new OutfitRules();
    }

    @Test
    void aPlainEverydayOutfit_breaksNoRule() {
        assertThat(rules.check(List.of(top(), bottom(), footwear(), outerwear(), accessory()), Set.of())).isEmpty();
    }

    @Test
    void piecesWithoutWearFacts_neverBreakARule() {
        List<Product> unprofiled = List.of(bare(GarmentRole.TOP), bare(GarmentRole.BOTTOM), bare(GarmentRole.FOOTWEAR),
                bare(GarmentRole.OUTERWEAR), bare(GarmentRole.ACCESSORY));

        assertThat(rules.check(unprofiled, Set.of())).isEmpty();
    }

    @Test
    void warmthSpread_aLightPieceWithAHeavyOne_breaksIt() {
        Product top = top();
        top.setWarmth(Warmth.LIGHT);
        Product boots = footwear();
        boots.setWarmth(Warmth.HEAVY);

        assertThat(rules.check(List.of(top, bottom(), boots), Set.of()))
                .containsExactly(new RuleViolation(OutfitRuleId.WARMTH_SPREAD, List.of(top.getId(), boots.getId())));
    }

    @Test
    void warmthSpread_lightWithMedium_keepsIt() {
        Product top = top();
        top.setWarmth(Warmth.LIGHT);

        assertThat(rules.check(List.of(top, bottom(), footwear()), Set.of())).isEmpty();
    }

    @Test
    void shortHem_aHeavyPieceOrAnythingButLightOpenOuterwear_breaksIt() {
        Product shorts = shorts();
        Product heavyTop = top();
        heavyTop.setWarmth(Warmth.HEAVY);
        Product mediumJacket = outerwear();
        Product coat = outerwear();
        coat.setWarmth(Warmth.LIGHT);
        coat.setLayerType(LayerType.COAT);

        assertThat(ids(rules.check(List.of(lightTop(), shorts, footwear(), mediumJacket), Set.of())))
                .containsExactly(OutfitRuleId.SHORT_HEM);
        assertThat(ids(rules.check(List.of(lightTop(), shorts, footwear(), coat), Set.of())))
                .containsExactly(OutfitRuleId.SHORT_HEM);
        assertThat(ids(rules.check(List.of(heavyTop, shorts, footwear()), Set.of())))
                .contains(OutfitRuleId.SHORT_HEM);
    }

    @Test
    void shortHem_aLightOpenLayer_keepsIt() {
        Product openShirt = outerwear();
        openShirt.setWarmth(Warmth.LIGHT);

        assertThat(rules.check(List.of(lightTop(), shorts(), footwear(), openShirt), Set.of())).isEmpty();
    }

    @Test
    void hoodOver_aHoodOverACollaredTopOrADress_breaksIt() {
        Product hoodie = outerwear();
        hoodie.setLayerType(LayerType.HOODED);
        Product shirt = top();
        shirt.setLayerType(LayerType.COLLARED);

        assertThat(rules.check(List.of(shirt, bottom(), footwear(), hoodie), Set.of()))
                .containsExactly(new RuleViolation(OutfitRuleId.HOOD_OVER, List.of(hoodie.getId(), shirt.getId())));
        assertThat(ids(rules.check(List.of(dress(), footwear(), hoodie), Set.of())))
                .containsExactly(OutfitRuleId.HOOD_OVER);
    }

    @Test
    void hoodOver_aHoodOverAnUnderlayer_keepsIt() {
        Product hoodie = outerwear();
        hoodie.setLayerType(LayerType.HOODED);

        assertThat(rules.check(List.of(top(), bottom(), footwear(), hoodie), Set.of())).isEmpty();
    }

    @Test
    void bulkyUnder_aVestOverABulkyTop_breaksIt() {
        Product sweater = top();
        sweater.setLayerType(LayerType.BULKY);
        Product vest = outerwear();
        vest.setLayerType(LayerType.VEST);

        assertThat(rules.check(List.of(sweater, bottom(), footwear(), vest), Set.of()))
                .containsExactly(new RuleViolation(OutfitRuleId.BULKY_UNDER, List.of(sweater.getId(), vest.getId())));
    }

    @Test
    void bulkyUnder_aCoatOrAnOpenLayerOverABulkyTop_keepsIt() {
        Product sweater = top();
        sweater.setLayerType(LayerType.BULKY);
        Product coat = outerwear();
        coat.setLayerType(LayerType.COAT);

        assertThat(rules.check(List.of(sweater, bottom(), footwear(), coat), Set.of())).isEmpty();
        assertThat(rules.check(List.of(sweater, bottom(), footwear(), outerwear()), Set.of())).isEmpty();
    }

    @Test
    void vestOverDress_aVestOverADress_breaksIt() {
        Product vest = outerwear();
        vest.setLayerType(LayerType.VEST);
        Product dress = dress();

        assertThat(rules.check(List.of(dress, footwear(), vest), Set.of()))
                .containsExactly(new RuleViolation(OutfitRuleId.VEST_OVER_DRESS, List.of(vest.getId(), dress.getId())));
    }

    @Test
    void vestOverDress_anOpenLayerOverADress_keepsIt() {
        assertThat(rules.check(List.of(dress(), footwear(), outerwear()), Set.of())).isEmpty();
    }

    @Test
    void drapedEthnic_aLongEthnicPieceWithOuterwear_breaksIt() {
        Product saree = ethnic(dress());
        Product shawl = ethnic(outerwear());

        assertThat(rules.check(List.of(saree, ethnic(footwear()), shawl), Set.of()))
                .containsExactly(new RuleViolation(OutfitRuleId.DRAPED_ETHNIC, List.of(saree.getId(), shawl.getId())));
    }

    @Test
    void drapedEthnic_aKneeLengthEthnicPieceWithEthnicOuterwear_keepsIt() {
        Product kurta = ethnic(dress());
        kurta.setGarmentLength(GarmentLength.KNEE);

        assertThat(rules.check(List.of(kurta, ethnic(footwear()), ethnic(outerwear())), Set.of())).isEmpty();
    }

    @Test
    void tradition_mixedCoresUniversalLayersOnEthnicAndEthnicShoesOnWestern_breakIt() {
        Product kurta = ethnic(top());
        Product jeans = bottom();
        Product jutti = ethnic(footwear());
        Product universalJacket = outerwear();
        universalJacket.setTradition(Tradition.UNIVERSAL);

        assertThat(rules.check(List.of(kurta, jeans, footwear()), Set.of()))
                .containsExactly(new RuleViolation(OutfitRuleId.TRADITION, List.of(kurta.getId(), jeans.getId())));
        assertThat(rules.check(List.of(kurta, ethnic(bottom()), footwear(), universalJacket), Set.of()))
                .containsExactly(new RuleViolation(OutfitRuleId.TRADITION, List.of(universalJacket.getId())));
        assertThat(rules.check(List.of(top(), bottom(), jutti), Set.of()))
                .containsExactly(new RuleViolation(OutfitRuleId.TRADITION, List.of(jutti.getId())));
    }

    @Test
    void tradition_anEthnicCoreWithJuttisOrAUniversalPiece_keepsIt() {
        Product universalBottom = bottom();
        universalBottom.setTradition(Tradition.UNIVERSAL);

        assertThat(rules.check(List.of(ethnic(top()), ethnic(bottom()), ethnic(footwear()), ethnic(outerwear())),
                Set.of())).isEmpty();
        assertThat(rules.check(List.of(ethnic(top()), universalBottom, ethnic(footwear())), Set.of())).isEmpty();
    }

    @Test
    void formalitySpread_piecesTwoStepsApart_breakIt() {
        Product shorts = shorts();
        Product blazer = outerwear();
        blazer.setWarmth(Warmth.LIGHT);
        blazer.setFormalityLevel(FormalityLevel.FORMAL);

        assertThat(rules.check(List.of(lightTop(), shorts, footwear(), blazer), Set.of())).singleElement()
                .satisfies(violation -> {
                    assertThat(violation.ruleId()).isEqualTo(OutfitRuleId.FORMALITY_SPREAD);
                    assertThat(violation.productIds()).contains(shorts.getId(), blazer.getId());
                });
    }

    @Test
    void formalitySpread_neighbouringLevels_keepIt() {
        Product shoes = footwear();
        shoes.setFormalityLevel(FormalityLevel.SMART);

        assertThat(rules.check(List.of(top(), bottom(), shoes), Set.of())).isEmpty();
    }

    @Test
    void oneBold_twoBoldPieces_breakIt() {
        Product shirt = top();
        shirt.setPatternLevel(PatternLevel.BOLD);
        Product scarf = accessory();
        scarf.setPatternLevel(PatternLevel.BOLD);

        assertThat(rules.check(List.of(shirt, bottom(), footwear(), scarf), Set.of()))
                .containsExactly(new RuleViolation(OutfitRuleId.ONE_BOLD, List.of(shirt.getId(), scarf.getId())));
    }

    @Test
    void oneBold_oneBoldPieceWithSubtleOnes_keepsIt() {
        Product shirt = top();
        shirt.setPatternLevel(PatternLevel.BOLD);
        Product trousers = bottom();
        trousers.setPatternLevel(PatternLevel.SUBTLE);

        assertThat(rules.check(List.of(shirt, trousers, footwear()), Set.of())).isEmpty();
    }

    @Test
    void relaxingWarmth_waivesOnlyTheWarmthRules() {
        Product shorts = shorts();
        Product heavyBoots = footwear();
        heavyBoots.setWarmth(Warmth.HEAVY);
        Product loudShirt = lightTop();
        loudShirt.setPatternLevel(PatternLevel.BOLD);
        shorts.setPatternLevel(PatternLevel.BOLD);
        List<Product> outfit = List.of(loudShirt, shorts, heavyBoots);

        assertThat(ids(rules.check(outfit, Set.of())))
                .containsExactly(OutfitRuleId.WARMTH_SPREAD, OutfitRuleId.SHORT_HEM, OutfitRuleId.ONE_BOLD);
        assertThat(ids(rules.check(outfit, Set.of(RelaxableRule.WARMTH)))).containsExactly(OutfitRuleId.ONE_BOLD);
    }

    @Test
    void relaxingFormality_waivesOnlyTheFormalitySpread() {
        Product kurta = ethnic(top());
        kurta.setFormalityLevel(FormalityLevel.FORMAL);
        Product trackPants = bottom();
        trackPants.setFormalityLevel(FormalityLevel.ACTIVE);
        List<Product> outfit = List.of(kurta, trackPants, footwear());

        assertThat(ids(rules.check(outfit, Set.of())))
                .containsExactly(OutfitRuleId.TRADITION, OutfitRuleId.FORMALITY_SPREAD);
        assertThat(ids(rules.check(outfit, EnumSet.allOf(RelaxableRule.class))))
                .containsExactly(OutfitRuleId.TRADITION);
    }

    @Test
    void anAnyWarmth_neverTakesPartInAWarmthRule() {
        Product bag = accessory();
        Product anyShoes = footwear();
        anyShoes.setWarmth(Warmth.ANY);

        assertThat(rules.check(List.of(lightTop(), shorts(), anyShoes, bag), Set.of())).isEmpty();
    }

    private static List<OutfitRuleId> ids(List<RuleViolation> violations) {
        return violations.stream().map(RuleViolation::ruleId).toList();
    }

    private static Product top() {
        return piece(GarmentRole.TOP, LayerType.UNDERLAYER, null);
    }

    private static Product lightTop() {
        Product top = top();
        top.setWarmth(Warmth.LIGHT);
        return top;
    }

    private static Product bottom() {
        return piece(GarmentRole.BOTTOM, null, GarmentLength.LONG);
    }

    private static Product shorts() {
        Product shorts = piece(GarmentRole.BOTTOM, null, GarmentLength.SHORT);
        shorts.setWarmth(Warmth.LIGHT);
        return shorts;
    }

    private static Product dress() {
        return piece(GarmentRole.FULL_BODY, null, GarmentLength.LONG);
    }

    private static Product footwear() {
        return piece(GarmentRole.FOOTWEAR, null, null);
    }

    private static Product outerwear() {
        return piece(GarmentRole.OUTERWEAR, LayerType.OPEN, null);
    }

    private static Product accessory() {
        Product accessory = piece(GarmentRole.ACCESSORY, null, null);
        accessory.setWarmth(Warmth.ANY);
        return accessory;
    }

    private static Product ethnic(Product piece) {
        piece.setTradition(Tradition.ETHNIC);
        return piece;
    }

    private static Product piece(GarmentRole role, LayerType layer, GarmentLength length) {
        return Product.builder()
                .id(UUID.randomUUID())
                .garmentRole(role)
                .warmth(Warmth.MEDIUM)
                .formalityLevel(FormalityLevel.CASUAL)
                .patternLevel(PatternLevel.PLAIN)
                .tradition(Tradition.WESTERN)
                .layerType(layer)
                .garmentLength(length)
                .build();
    }

    private static Product bare(GarmentRole role) {
        return Product.builder().id(UUID.randomUUID()).garmentRole(role).build();
    }
}
