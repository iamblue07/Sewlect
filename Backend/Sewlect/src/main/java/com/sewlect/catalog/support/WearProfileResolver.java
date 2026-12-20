package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.WearProfileSubject;
import com.sewlect.catalog.domain.WearResolution;
import com.sewlect.catalog.domain.WearValue;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentLength;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.LayerType;
import com.sewlect.common.taxonomy.enums.PatternLevel;
import com.sewlect.common.taxonomy.enums.PinnedAttribute;
import com.sewlect.common.taxonomy.enums.Tradition;
import com.sewlect.common.taxonomy.enums.Warmth;
import com.sewlect.common.taxonomy.support.CatalogVocabulary;
import com.sewlect.common.taxonomy.support.PinnedAttributeValues;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.Collections;
import java.util.EnumMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.regex.Pattern;

@Component
@AllArgsConstructor
public class WearProfileResolver {

    static final String SPORTS_USAGE = CatalogVocabulary.USAGE_SPORTS;
    static final String PARTY_USAGE = CatalogVocabulary.USAGE_PARTY;

    static final Set<String> ATHLETIC_ARTICLE_TYPES = Set.of("Track Pants", "Sports Shoes", "Sports Sandals",
            "Wristbands");

    static final List<String> SPORT_WORDS = List.of("gym", "sports", "sport", "soccer", "football", "tennis",
            "hiking", "athleisure", "sporty", "sporting", "cricket", "cycling", "training", "swimming");
    static final List<String> SMART_WORDS = List.of("semi", "business", "smart", "professional", "preppy",
            "elegant", "dressy", "office", "party", "evening", "festive", "cocktail", "wedding", "reception");
    static final List<String> SMART_WHOLE_WORDS = List.of("work", "works", "workwear");

    static final Set<String> UNIVERSAL_CLOTHING = Set.of("Leggings", "Stoles");
    static final Set<String> AMBIGUOUS_TRADITION = Set.of("Tops", "Tunics", "Dresses", "Skirts", "Jackets");

    static final List<String> BOLD_WORDS = List.of("floral", "print", "graphic", "paisley", "tropical",
            "camouflage", "camo", "animal", "logo", "tie-dye");
    static final List<String> SUBTLE_WORDS = List.of("stripe", "pinstripe", "check", "plaid", "texture",
            "geometric", "woven", "quilt", "color-block", "mesh", "herringbone", "houndstooth");
    static final List<String> PLAIN_WORDS = List.of("solid", "plain");
    static final List<String> PLAIN_WHOLE_WORDS = List.of("none");

    static final Map<String, Warmth> WARMTH_BY_ARTICLE_TYPE = Map.ofEntries(
            Map.entry("Shorts", Warmth.LIGHT),
            Map.entry("Capris", Warmth.LIGHT),
            Map.entry("Flip Flops", Warmth.LIGHT),
            Map.entry("Sandals", Warmth.LIGHT),
            Map.entry("Sports Sandals", Warmth.LIGHT),
            Map.entry("Sunglasses", Warmth.LIGHT),
            Map.entry("Mufflers", Warmth.HEAVY),
            Map.entry("Gloves", Warmth.HEAVY)
    );
    static final Set<String> SEASONLESS_ACCESSORIES = Set.of("Backpacks", "Bangle", "Belts", "Bracelet",
            "Clutches", "Cufflinks", "Duffel Bag", "Earrings", "Hair Accessory", "Handbags", "Headband",
            "Jewellery Set", "Laptop Bag", "Messenger Bag", "Mobile Pouch", "Necklace and Chains", "Pendant", "Ring",
            "Rucksacks", "Suspenders", "Tablet Sleeve", "Ties", "Ties and Cufflinks", "Travel Accessory",
            "Trolley Bag", "Waist Pouch", "Wallets", CatalogVocabulary.ARTICLE_TYPE_WATCHES,
            "Wristbands");
    static final List<String> HEAVY_MATERIALS = List.of("wool", "fleece", "flannel", "quilt", "puffer", "thermal",
            "sherpa");
    static final List<String> HEAVY_WHOLE_WORDS = List.of("down");
    static final List<String> LIGHT_MATERIALS = List.of("linen", "chiffon", "georgette", "mesh", "lightweight",
            "light weight", "sheer");

    static final Map<String, LayerType> LAYER_TYPE_BY_ARTICLE_TYPE = Map.ofEntries(
            Map.entry("Shirts", LayerType.COLLARED),
            Map.entry("Kurtas", LayerType.COLLARED),
            Map.entry("Kurtis", LayerType.COLLARED),
            Map.entry("Sweaters", LayerType.BULKY),
            Map.entry("Sweatshirts", LayerType.BULKY),
            Map.entry("Blazers", LayerType.OPEN),
            Map.entry("Suits", LayerType.OPEN),
            Map.entry("Shrug", LayerType.OPEN),
            Map.entry("Waistcoat", LayerType.VEST),
            Map.entry("Nehru Jackets", LayerType.VEST)
    );

    static final Map<String, GarmentLength> LENGTH_BY_ARTICLE_TYPE = Map.ofEntries(
            Map.entry("Shorts", GarmentLength.SHORT),
            Map.entry("Rompers", GarmentLength.SHORT),
            Map.entry("Capris", GarmentLength.KNEE),
            Map.entry("Trousers", GarmentLength.LONG),
            Map.entry("Jeans", GarmentLength.LONG),
            Map.entry("Track Pants", GarmentLength.LONG),
            Map.entry("Leggings", GarmentLength.LONG),
            Map.entry("Jeggings", GarmentLength.LONG),
            Map.entry("Tights", GarmentLength.LONG),
            Map.entry("Churidar", GarmentLength.LONG),
            Map.entry("Salwar", GarmentLength.LONG),
            Map.entry("Patiala", GarmentLength.LONG),
            Map.entry("Rain Trousers", GarmentLength.LONG),
            Map.entry("Sarees", GarmentLength.LONG),
            Map.entry("Lehenga Choli", GarmentLength.LONG)
    );

    private static final Pattern SPORT = words(SPORT_WORDS, List.of());
    private static final Pattern FORMAL = Pattern.compile("\\bformal");
    private static final Pattern SEMI = Pattern.compile("\\bsemi");
    private static final Pattern SMART = words(SMART_WORDS, SMART_WHOLE_WORDS);
    private static final Pattern BOLD = words(BOLD_WORDS, List.of());
    private static final Pattern SUBTLE = words(SUBTLE_WORDS, List.of());
    private static final Pattern PLAIN = words(PLAIN_WORDS, PLAIN_WHOLE_WORDS);
    private static final Pattern HEAVY = words(HEAVY_MATERIALS, HEAVY_WHOLE_WORDS);
    private static final Pattern LIGHT = words(LIGHT_MATERIALS, List.of());
    private static final Pattern BUTTON_DOWN = Pattern.compile("\\bbutton down\\b");

    private final PinnedAttributeValues pinnedAttributeValues;

    public WearResolution resolve(WearProfileSubject subject) {
        Map<WearAttribute, WearValue> settled = new EnumMap<>(WearAttribute.class);
        List<WearAttribute> open = new ArrayList<>();
        for (WearAttribute attribute : WearAttribute.values()) {
            if (!attribute.appliesTo(subject.garmentRole())) {
                continue;
            }
            rule(attribute, subject).ifPresentOrElse(value -> settled.put(attribute, value), () -> open.add(attribute));
        }
        return new WearResolution(Collections.unmodifiableMap(settled), List.copyOf(open));
    }

    private Optional<WearValue> rule(WearAttribute attribute, WearProfileSubject subject) {
        return switch (attribute) {
            case WARMTH -> warmth(subject);
            case FORMALITY_LEVEL -> formality(subject);
            case TRADITION -> tradition(subject);
            case PATTERN_LEVEL -> pattern(subject);
            case LAYER_TYPE -> layerType(subject);
            case GARMENT_LENGTH -> length(subject);
        };
    }

    private Optional<WearValue> formality(WearProfileSubject subject) {
        if (SPORTS_USAGE.equals(subject.usage()) || contains(ATHLETIC_ARTICLE_TYPES, subject.articleType())) {
            return Optional.of(WearValue.rule(FormalityLevel.ACTIVE));
        }
        String occasion = normalize(subject.occasion());
        String formality = normalize(subject.formality());
        if (SPORT.matcher(occasion).find() || SPORT.matcher(formality).find()) {
            return Optional.of(WearValue.keyword(FormalityLevel.ACTIVE));
        }
        if (FORMAL.matcher(formality).find() && !SEMI.matcher(formality).find()) {
            return Optional.of(WearValue.keyword(FormalityLevel.FORMAL));
        }
        if (PARTY_USAGE.equals(subject.usage())) {
            return Optional.of(WearValue.rule(FormalityLevel.SMART));
        }
        if (SMART.matcher(formality).find() || SMART.matcher(occasion).find()) {
            return Optional.of(WearValue.keyword(FormalityLevel.SMART));
        }
        if (formality.isBlank()) {
            return Optional.empty();
        }
        return Optional.of(WearValue.keyword(FormalityLevel.CASUAL));
    }

    private Optional<WearValue> tradition(WearProfileSubject subject) {
        boolean pinnedEthnic = pinnedAttributeValues.pin(subject.articleType(), PinnedAttribute.USAGE)
                .filter(PinnedAttributeValues.ETHNIC::equals)
                .isPresent();
        if (pinnedEthnic || PinnedAttributeValues.ETHNIC.equals(subject.usage())) {
            return Optional.of(WearValue.rule(Tradition.ETHNIC));
        }
        GarmentRole role = subject.garmentRole();
        if (role == GarmentRole.FOOTWEAR || role == GarmentRole.ACCESSORY
                || contains(UNIVERSAL_CLOTHING, subject.articleType())) {
            return Optional.of(WearValue.rule(Tradition.UNIVERSAL));
        }
        if (contains(AMBIGUOUS_TRADITION, subject.articleType())) {
            return Optional.empty();
        }
        return Optional.of(WearValue.rule(Tradition.WESTERN));
    }

    private Optional<WearValue> pattern(WearProfileSubject subject) {
        String pattern = normalize(subject.pattern());
        if (BOLD.matcher(pattern).find()) {
            return Optional.of(WearValue.keyword(PatternLevel.BOLD));
        }
        if (SUBTLE.matcher(pattern).find()) {
            return Optional.of(WearValue.keyword(PatternLevel.SUBTLE));
        }
        if (PLAIN.matcher(pattern).find()) {
            return Optional.of(WearValue.keyword(PatternLevel.PLAIN));
        }
        return Optional.empty();
    }

    private Optional<WearValue> warmth(WearProfileSubject subject) {
        String articleType = subject.articleType();
        Warmth byArticleType = articleType != null ? WARMTH_BY_ARTICLE_TYPE.get(articleType) : null;
        if (byArticleType != null) {
            return Optional.of(WearValue.rule(byArticleType));
        }
        if (subject.garmentRole() == GarmentRole.ACCESSORY && contains(SEASONLESS_ACCESSORIES, articleType)) {
            return Optional.of(WearValue.rule(Warmth.ANY));
        }
        String material = BUTTON_DOWN.matcher(normalize(subject.materialGuess())).replaceAll(" ");
        boolean heavy = HEAVY.matcher(material).find();
        boolean light = LIGHT.matcher(material).find();
        if (heavy == light) {
            return Optional.empty();
        }
        return Optional.of(WearValue.keyword(heavy ? Warmth.HEAVY : Warmth.LIGHT));
    }

    private Optional<WearValue> layerType(WearProfileSubject subject) {
        String articleType = subject.articleType();
        return Optional.ofNullable(articleType != null ? LAYER_TYPE_BY_ARTICLE_TYPE.get(articleType) : null)
                .filter(layerType -> layerType.role() == subject.garmentRole())
                .map(WearValue::rule);
    }

    private Optional<WearValue> length(WearProfileSubject subject) {
        String articleType = subject.articleType();
        return Optional.ofNullable(articleType != null ? LENGTH_BY_ARTICLE_TYPE.get(articleType) : null)
                .map(WearValue::rule);
    }

    static String normalize(@Nullable String text) {
        if (text == null) {
            return "";
        }
        String words = text.toLowerCase(Locale.ROOT)
                .replace("colour", "color")
                .replaceAll("[^a-z]+", " ")
                .replaceAll("\\bcolor block", "colorblock")
                .replaceAll("\\btie dye", "tiedye")
                .strip();
        return words.isEmpty() ? "" : " " + words + " ";
    }

    private static Pattern words(List<String> wordStarts, List<String> wholeWords) {
        List<String> alternatives = new ArrayList<>();
        wordStarts.forEach(word -> alternatives.add(Pattern.quote(normalize(word).strip())));
        wholeWords.forEach(word -> alternatives.add(Pattern.quote(normalize(word).strip()) + "\\b"));
        return Pattern.compile("\\b(?:" + String.join("|", alternatives) + ")");
    }

    private static boolean contains(Set<String> values, @Nullable String value) {
        return value != null && values.contains(value);
    }
}
