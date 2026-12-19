package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.WearProfileSubject;
import com.sewlect.catalog.domain.WearResolution;
import com.sewlect.catalog.domain.WearValue;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.catalog.enums.WearSource;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.support.GarmentRoleResolver;
import com.sewlect.common.taxonomy.support.PinnedAttributeValues;
import org.jspecify.annotations.Nullable;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class WearProfileResolverTest {

    private final WearProfileResolver resolver = new WearProfileResolver(new PinnedAttributeValues());
    private final GarmentRoleResolver roles = new GarmentRoleResolver();

    @ParameterizedTest(name = "formality \"{0}\" -> {1}")
    @CsvSource(nullValues = "NULL", value = {
            "casual, CASUAL",
            "Casual, CASUAL",
            "formal, FORMAL",
            "Formal wear, FORMAL",
            "business formal, FORMAL",
            "semi-formal, SMART",
            "semiformal, SMART",
            "Semi Formal, SMART",
            "business casual, SMART",
            "business, SMART",
            "smart casual, SMART",
            "work, SMART",
            "workwear, SMART",
            "professional, SMART",
            "preppy, SMART",
            "elegant, SMART",
            "dressy, SMART",
            "office, SMART",
            "informal, CASUAL",
            "party, SMART",
            "evening, SMART",
            "festive, SMART",
            "cocktail, SMART",
            "wedding guest, SMART",
            "reception, SMART",
            "relaxed, CASUAL"
    })
    void formality_mapsTheEnrichmentText(String formality, String expected) {
        assertResolved(resolve(subject("Shirts", "Casual").formality(formality)), WearAttribute.FORMALITY_LEVEL,
                expected, WearSource.KEYWORD);
    }

    @ParameterizedTest(name = "occasion \"{0}\" -> ACTIVE")
    @CsvSource({"gym", "Sports", "sport", "soccer", "football", "tennis", "hiking", "athleisure", "cricket",
            "cycling", "training", "swimming", "sporting events", "gym and running"})
    void formality_aSportOccasion_isActiveByKeyword(String occasion) {
        assertResolved(resolve(subject("Tshirts", "Casual").formality("formal").occasion(occasion)),
                WearAttribute.FORMALITY_LEVEL, "ACTIVE", WearSource.KEYWORD);
    }

    @Test
    void formality_aSportyFormality_isActiveByKeyword() {
        assertResolved(resolve(subject("Tshirts", "Casual").formality("sporty")), WearAttribute.FORMALITY_LEVEL,
                "ACTIVE", WearSource.KEYWORD);
    }

    @Test
    void formality_workoutIsNotWork() {
        assertResolved(resolve(subject("Tshirts", "Casual").formality("workout")), WearAttribute.FORMALITY_LEVEL,
                "CASUAL", WearSource.KEYWORD);
    }

    @ParameterizedTest(name = "{0} -> ACTIVE by rule")
    @CsvSource({"Track Pants", "Sports Shoes", "Sports Sandals", "Wristbands"})
    void formality_anAthleticArticleType_isActiveByRule(String articleType) {
        assertResolved(resolve(subject(articleType, "Casual").formality("formal")), WearAttribute.FORMALITY_LEVEL,
                "ACTIVE", WearSource.RULE);
    }

    @Test
    void formality_sportsUsage_isActiveByRuleEvenWithoutFormality() {
        assertResolved(resolve(subject("Tshirts", "Sports").formality(null)), WearAttribute.FORMALITY_LEVEL,
                "ACTIVE", WearSource.RULE);
    }

    @Test
    void formality_partyUsage_isSmartByRuleOverACasualFormality() {
        assertResolved(resolve(subject("Dresses", "Party").formality("casual")), WearAttribute.FORMALITY_LEVEL,
                "SMART", WearSource.RULE);
    }

    @Test
    void formality_partyUsage_neverLowersAFormalPiece() {
        assertResolved(resolve(subject("Dresses", "Party").formality("formal")), WearAttribute.FORMALITY_LEVEL,
                "FORMAL", WearSource.KEYWORD);
    }

    @ParameterizedTest(name = "occasion \"{0}\" -> SMART")
    @CsvSource({"evening out", "a wedding", "festive season", "cocktail party", "office"})
    void formality_aDressyOccasion_isSmartByKeyword(String occasion) {
        assertResolved(resolve(subject("Shirts", "Casual").formality("casual").occasion(occasion)),
                WearAttribute.FORMALITY_LEVEL, "SMART", WearSource.KEYWORD);
    }

    @ParameterizedTest
    @CsvSource(nullValues = "NULL", value = {"NULL", "''", "'   '", "'--'"})
    void formality_missing_isLeftForTheJudge(@Nullable String formality) {
        assertOpen(resolve(subject("Shirts", "Casual").formality(formality)), WearAttribute.FORMALITY_LEVEL);
    }

    @ParameterizedTest(name = "{0} / {1} -> {2}")
    @CsvSource({
            "Kurtas, Casual, ETHNIC",
            "Sarees, NA, ETHNIC",
            "Dupatta, Casual, ETHNIC",
            "Nehru Jackets, Formal, ETHNIC",
            "Shirts, Ethnic, ETHNIC",
            "Casual Shoes, Ethnic, ETHNIC",
            "Casual Shoes, Casual, UNIVERSAL",
            "Watches, Formal, UNIVERSAL",
            "Leggings, Casual, UNIVERSAL",
            "Stoles, Casual, UNIVERSAL",
            "Shirts, Casual, WESTERN",
            "Jeans, Casual, WESTERN",
            "Blazers, Formal, WESTERN",
            "Tops, Ethnic, ETHNIC",
            "Dresses, Ethnic, ETHNIC"
    })
    void tradition_isSettledByRule(String articleType, String usage, String expected) {
        assertResolved(resolve(subject(articleType, usage)), WearAttribute.TRADITION, expected, WearSource.RULE);
    }

    @ParameterizedTest
    @CsvSource({"Tops", "Tunics", "Dresses", "Skirts", "Jackets"})
    void tradition_anAmbiguousTypeWithoutEthnicUsage_isLeftForTheJudge(String articleType) {
        assertOpen(resolve(subject(articleType, "Casual")), WearAttribute.TRADITION);
    }

    @ParameterizedTest(name = "pattern \"{0}\" -> {1}")
    @CsvSource(nullValues = "NULL", value = {
            "solid, PLAIN",
            "Solid colour, PLAIN",
            "plain, PLAIN",
            "none, PLAIN",
            "None, PLAIN",
            "striped, SUBTLE",
            "stripes, SUBTLE",
            "pinstripe, SUBTLE",
            "checkered, SUBTLE",
            "checked, SUBTLE",
            "plaid, SUBTLE",
            "textured, SUBTLE",
            "geometric, SUBTLE",
            "woven, SUBTLE",
            "quilted, SUBTLE",
            "color-blocked, SUBTLE",
            "colour block, SUBTLE",
            "colorblock, SUBTLE",
            "mesh panels, SUBTLE",
            "floral, BOLD",
            "graphic print, BOLD",
            "printed, BOLD",
            "paisley, BOLD",
            "tropical, BOLD",
            "camouflage, BOLD",
            "camo, BOLD",
            "animal print, BOLD",
            "logo, BOLD",
            "tie-dye, BOLD",
            "tie dyed, BOLD",
            "solid with logo, BOLD",
            "striped floral, BOLD",
            "solid with stripes, SUBTLE"
    })
    void pattern_mapsTheEnrichmentText(String pattern, String expected) {
        assertResolved(resolve(subject("Shirts", "Casual").pattern(pattern)), WearAttribute.PATTERN_LEVEL, expected,
                WearSource.KEYWORD);
    }

    @ParameterizedTest
    @CsvSource(nullValues = "NULL", value = {"NULL", "''", "ombre", "nonetheless", "sequinned"})
    void pattern_noKnownWord_isLeftForTheJudge(@Nullable String pattern) {
        assertOpen(resolve(subject("Shirts", "Casual").pattern(pattern)), WearAttribute.PATTERN_LEVEL);
    }

    @ParameterizedTest(name = "{0} -> {1}")
    @CsvSource({
            "Shorts, LIGHT", "Capris, LIGHT", "Flip Flops, LIGHT", "Sandals, LIGHT", "Sports Sandals, LIGHT",
            "Sunglasses, LIGHT", "Mufflers, HEAVY", "Gloves, HEAVY",
            "Watches, ANY", "Handbags, ANY", "Belts, ANY", "Wallets, ANY", "Ties, ANY", "Cufflinks, ANY",
            "Earrings, ANY", "Backpacks, ANY", "Wristbands, ANY"
    })
    void warmth_byArticleType(String articleType, String expected) {
        assertResolved(resolve(subject(articleType, "Casual").material("wool")), WearAttribute.WARMTH, expected,
                WearSource.RULE);
    }

    @ParameterizedTest(name = "material \"{0}\" -> {1}")
    @CsvSource({
            "wool, HEAVY", "wool blend, HEAVY", "woollen, HEAVY", "fleece, HEAVY", "flannel, HEAVY",
            "quilted polyester, HEAVY", "down, HEAVY", "duck down fill, HEAVY", "puffer, HEAVY", "thermal, HEAVY",
            "sherpa, HEAVY",
            "linen, LIGHT", "linen blend, LIGHT", "chiffon, LIGHT", "georgette, LIGHT", "mesh, LIGHT",
            "lightweight cotton, LIGHT", "light-weight jersey, LIGHT", "sheer, LIGHT"
    })
    void warmth_byMaterialKeyword(String material, String expected) {
        assertResolved(resolve(subject("Shirts", "Casual").material(material)), WearAttribute.WARMTH, expected,
                WearSource.KEYWORD);
    }

    @ParameterizedTest
    @CsvSource(nullValues = "NULL", value = {"cotton", "NULL", "''", "wool and linen", "button-down cotton",
            "polyester"})
    void warmth_noOrConflictingKeyword_isLeftForTheJudge(@Nullable String material) {
        assertOpen(resolve(subject("Shirts", "Casual").material(material)), WearAttribute.WARMTH);
    }

    @Test
    void warmth_aSeasonlessTypeOutsideTheAccessoryRole_isNotAny() {
        WearResolution resolution = resolve(subject("Watches", "Casual").role(GarmentRole.TOP).material("steel"));

        assertOpen(resolution, WearAttribute.WARMTH);
    }

    @ParameterizedTest(name = "{0} -> {1}")
    @CsvSource({
            "Shirts, COLLARED", "Kurtas, COLLARED", "Kurtis, COLLARED", "Sweaters, BULKY", "Sweatshirts, BULKY",
            "Blazers, OPEN", "Suits, OPEN", "Shrug, OPEN", "Waistcoat, VEST", "Nehru Jackets, VEST"
    })
    void layerType_byArticleType(String articleType, String expected) {
        assertResolved(resolve(subject(articleType, "Casual")), WearAttribute.LAYER_TYPE, expected, WearSource.RULE);
    }

    @ParameterizedTest
    @CsvSource({"Tshirts", "Tops", "Tunics", "Jackets", "Rain Jacket"})
    void layerType_otherTopsAndOuterwear_areLeftForTheJudge(String articleType) {
        assertOpen(resolve(subject(articleType, "Casual")), WearAttribute.LAYER_TYPE);
    }

    @Test
    void layerType_aRuleWhoseRoleDiffersFromTheProducts_isLeftForTheJudge() {
        assertOpen(resolve(subject("Shirts", "Casual").role(GarmentRole.OUTERWEAR)), WearAttribute.LAYER_TYPE);
    }

    @ParameterizedTest(name = "{0} -> {1}")
    @CsvSource({
            "Shorts, SHORT", "Rompers, SHORT", "Capris, KNEE", "Trousers, LONG", "Jeans, LONG", "Track Pants, LONG",
            "Leggings, LONG", "Jeggings, LONG", "Tights, LONG", "Churidar, LONG", "Salwar, LONG", "Patiala, LONG",
            "Rain Trousers, LONG", "Sarees, LONG", "Lehenga Choli, LONG"
    })
    void length_byArticleType(String articleType, String expected) {
        assertResolved(resolve(subject(articleType, "Casual")), WearAttribute.GARMENT_LENGTH, expected,
                WearSource.RULE);
    }

    @ParameterizedTest
    @CsvSource({"Skirts", "Dresses", "Jumpsuit"})
    void length_skirtsDressesAndJumpsuits_areLeftForTheJudge(String articleType) {
        assertOpen(resolve(subject(articleType, "Casual")), WearAttribute.GARMENT_LENGTH);
    }

    @ParameterizedTest
    @CsvSource({"FOOTWEAR", "ACCESSORY", "BOTTOM", "FULL_BODY"})
    void layerType_doesNotApplyOutsideTopsAndOuterwear(GarmentRole role) {
        WearResolution resolution = resolve(subject("Shirts", "Casual").role(role));

        assertThat(resolution.settled()).doesNotContainKey(WearAttribute.LAYER_TYPE);
        assertThat(resolution.open()).doesNotContain(WearAttribute.LAYER_TYPE);
    }

    @ParameterizedTest
    @CsvSource({"FOOTWEAR", "ACCESSORY", "TOP", "OUTERWEAR"})
    void length_doesNotApplyOutsideBottomsAndFullBody(GarmentRole role) {
        WearResolution resolution = resolve(subject("Shorts", "Casual").role(role));

        assertThat(resolution.settled()).doesNotContainKey(WearAttribute.GARMENT_LENGTH);
        assertThat(resolution.open()).doesNotContain(WearAttribute.GARMENT_LENGTH);
    }

    @Test
    void aFullyKnownProduct_leavesNothingOpen() {
        WearResolution resolution = resolve(subject("Jeans", "Casual").formality("casual").pattern("solid")
                .material("denim cotton"));

        assertThat(resolution.open()).containsExactly(WearAttribute.WARMTH);

        WearResolution shorts = resolve(subject("Shorts", "Casual").formality("casual").pattern("solid"));
        assertThat(shorts.open()).isEmpty();
        assertThat(shorts.settled()).containsOnlyKeys(WearAttribute.WARMTH, WearAttribute.FORMALITY_LEVEL,
                WearAttribute.TRADITION, WearAttribute.PATTERN_LEVEL, WearAttribute.GARMENT_LENGTH);
    }

    @Test
    void anUnknownArticleType_isHandledWithoutRules() {
        WearResolution resolution = resolve(subject(null, null).role(GarmentRole.TOP).formality(null).pattern(null));

        assertThat(resolution.open()).containsExactly(WearAttribute.WARMTH, WearAttribute.FORMALITY_LEVEL,
                WearAttribute.PATTERN_LEVEL, WearAttribute.LAYER_TYPE);
        assertThat(resolution.settled().get(WearAttribute.TRADITION).value().name()).isEqualTo("WESTERN");
    }

    private WearResolution resolve(SubjectBuilder builder) {
        return resolver.resolve(builder.build());
    }

    private SubjectBuilder subject(@Nullable String articleType, @Nullable String usage) {
        GarmentRole role = articleType == null ? GarmentRole.TOP : roles.resolve(articleType).orElse(GarmentRole.TOP);
        return new SubjectBuilder(articleType, usage, role);
    }

    private static void assertResolved(WearResolution resolution, WearAttribute attribute, String value,
                                       WearSource source) {
        WearValue resolved = resolution.settled().get(attribute);
        assertThat(resolved).as("%s is settled", attribute).isNotNull();
        assertThat(resolved.value().name()).isEqualTo(value);
        assertThat(resolved.source()).isEqualTo(source);
        assertThat(resolved.confidence()).isNull();
        assertThat(resolution.open()).doesNotContain(attribute);
    }

    private static void assertOpen(WearResolution resolution, WearAttribute attribute) {
        assertThat(resolution.open()).contains(attribute);
        assertThat(resolution.settled()).doesNotContainKey(attribute);
    }

    private static final class SubjectBuilder {

        private final @Nullable String articleType;
        private final @Nullable String usage;
        private GarmentRole role;
        private @Nullable String formality = "casual";
        private @Nullable String occasion;
        private @Nullable String pattern = "solid";
        private @Nullable String material = "cotton";

        private SubjectBuilder(@Nullable String articleType, @Nullable String usage, GarmentRole role) {
            this.articleType = articleType;
            this.usage = usage;
            this.role = role;
        }

        SubjectBuilder role(GarmentRole value) {
            role = value;
            return this;
        }

        SubjectBuilder formality(@Nullable String value) {
            formality = value;
            return this;
        }

        SubjectBuilder occasion(@Nullable String value) {
            occasion = value;
            return this;
        }

        SubjectBuilder pattern(@Nullable String value) {
            pattern = value;
            return this;
        }

        SubjectBuilder material(@Nullable String value) {
            material = value;
            return this;
        }

        WearProfileSubject build() {
            return new WearProfileSubject(UUID.randomUUID(), "A product", "Name", articleType, usage, role,
                    formality, occasion, pattern, material, Map.of());
        }
    }
}
