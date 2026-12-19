package com.sewlect.outfit.engine;

import com.sewlect.catalog.domain.SlotQuery;
import com.sewlect.catalog.domain.StartPiece;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentLength;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.LayerType;
import com.sewlect.common.taxonomy.enums.PatternLevel;
import com.sewlect.common.taxonomy.enums.Tradition;
import com.sewlect.common.taxonomy.enums.Warmth;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Random;
import java.util.Set;
import java.util.UUID;

final class InMemoryCatalog {

    static final int DIMENSIONS = 16;

    private static final Map<GarmentRole, List<String>> ARTICLE_TYPES = Map.of(
            GarmentRole.TOP, List.of("Tshirts", "Shirts", "Sweaters", "Tops", "Polos"),
            GarmentRole.BOTTOM, List.of("Jeans", "Trousers", "Shorts", "Skirts"),
            GarmentRole.FULL_BODY, List.of("Dresses", "Jumpsuit"),
            GarmentRole.FOOTWEAR, List.of("Casual Shoes", "Sneakers", "Boots", "Sandals"),
            GarmentRole.OUTERWEAR, List.of("Jackets", "Coats", "Blazers"),
            GarmentRole.ACCESSORY, List.of("Belts", "Watches", "Caps"));
    private static final List<String> COLORS = List.of("Black", "White", "Navy Blue", "Red", "Green", "Yellow",
            "Pink", "Beige", "Grey", "Purple");
    private static final List<String> GENDERS = List.of("Men", "Women", "Unisex");

    private final Map<UUID, Product> products = new LinkedHashMap<>();
    private final Map<UUID, UUID> firstStyleTags = new LinkedHashMap<>();

    static InMemoryCatalog generate(int perRole, long seed) {
        InMemoryCatalog catalog = new InMemoryCatalog();
        Random random = new Random(seed);
        List<UUID> styleTags = List.of(UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID());
        for (GarmentRole role : ARTICLE_TYPES.keySet()) {
            for (int i = 0; i < perRole; i++) {
                Product product = randomProduct(role, random);
                catalog.add(product, styleTags.get(random.nextInt(styleTags.size())));
            }
        }
        return catalog;
    }

    Product add(Product product, UUID firstStyleTag) {
        products.put(product.getId(), product);
        firstStyleTags.put(product.getId(), firstStyleTag);
        return product;
    }

    void clear() {
        products.clear();
        firstStyleTags.clear();
    }

    Collection<Product> all() {
        return products.values();
    }

    Optional<Product> findById(UUID productId) {
        return Optional.ofNullable(products.get(productId));
    }

    List<StartPiece> findStartPieces(Set<GarmentRole> roles, Set<String> genders, BigDecimal priceCeiling) {
        return products.values().stream()
                .filter(product -> roles.contains(product.getGarmentRole()))
                .filter(product -> genders.contains(product.getGender()))
                .filter(product -> product.getBasePrice().compareTo(priceCeiling) <= 0)
                .map(product -> new StartPiece(product.getId(), product.getGarmentRole(), product.getArticleType(),
                        product.getPrimaryColor(), product.getWarmth(), firstStyleTags.get(product.getId())))
                .toList();
    }

    List<Product> findSlotCandidates(SlotQuery query) {
        return products.values().stream()
                .filter(product -> product.getGarmentRole() == query.role())
                .filter(product -> query.genders().contains(product.getGender()))
                .filter(product -> product.getBasePrice().compareTo(query.priceCeiling()) <= 0)
                .filter(product -> query.articleType() == null || query.articleType().equals(product.getArticleType()))
                .filter(product -> !query.excludedIds().contains(product.getId()))
                .filter(product -> matchesFilters(product, query.wearFilters()))
                .sorted(Comparator.comparingDouble((Product product) -> dot(query.reference(),
                        product.getTextEmbedding())).reversed())
                .limit(query.limit())
                .toList();
    }

    static float[] unitVector(Random random) {
        float[] vector = new float[DIMENSIONS];
        double length = 0;
        for (int i = 0; i < DIMENSIONS; i++) {
            vector[i] = (float) random.nextGaussian();
            length += vector[i] * vector[i];
        }
        for (int i = 0; i < DIMENSIONS; i++) {
            vector[i] = (float) (vector[i] / Math.sqrt(length));
        }
        return vector;
    }

    static Product.ProductBuilder piece(GarmentRole role, String articleType) {
        return Product.builder()
                .id(UUID.randomUUID())
                .garmentRole(role)
                .articleType(articleType)
                .gender("Unisex")
                .primaryColor("Black")
                .basePrice(new BigDecimal("20"))
                .tradition(Tradition.WESTERN)
                .formalityLevel(FormalityLevel.CASUAL)
                .patternLevel(PatternLevel.PLAIN)
                .warmth(role == GarmentRole.ACCESSORY ? Warmth.ANY : Warmth.MEDIUM)
                .layerType(role == GarmentRole.TOP ? LayerType.UNDERLAYER
                        : role == GarmentRole.OUTERWEAR ? LayerType.OPEN : null)
                .garmentLength(role == GarmentRole.BOTTOM || role == GarmentRole.FULL_BODY ? GarmentLength.LONG : null)
                .textEmbedding(unitVector(new Random(articleType.hashCode())));
    }

    private static Product randomProduct(GarmentRole role, Random random) {
        List<String> types = ARTICLE_TYPES.get(role);
        Warmth warmth = role == GarmentRole.ACCESSORY
                ? Warmth.ANY
                : List.of(Warmth.LIGHT, Warmth.MEDIUM, Warmth.MEDIUM, Warmth.HEAVY).get(random.nextInt(4));
        return Product.builder()
                .id(UUID.randomUUID())
                .garmentRole(role)
                .articleType(types.get(random.nextInt(types.size())))
                .gender(GENDERS.get(random.nextInt(GENDERS.size())))
                .primaryColor(COLORS.get(random.nextInt(COLORS.size())))
                .basePrice(BigDecimal.valueOf(10 + random.nextInt(60)))
                .tradition(Tradition.WESTERN)
                .formalityLevel(List.of(FormalityLevel.CASUAL, FormalityLevel.CASUAL, FormalityLevel.SMART)
                        .get(random.nextInt(3)))
                .patternLevel(List.of(PatternLevel.PLAIN, PatternLevel.PLAIN, PatternLevel.SUBTLE, PatternLevel.BOLD)
                        .get(random.nextInt(4)))
                .warmth(warmth)
                .layerType(layerType(role, random))
                .garmentLength(role == GarmentRole.BOTTOM || role == GarmentRole.FULL_BODY
                        ? List.of(GarmentLength.LONG, GarmentLength.KNEE).get(random.nextInt(2))
                        : null)
                .textEmbedding(unitVector(random))
                .build();
    }

    private static LayerType layerType(GarmentRole role, Random random) {
        if (role != GarmentRole.TOP && role != GarmentRole.OUTERWEAR) {
            return null;
        }
        List<LayerType> types = role == GarmentRole.TOP
                ? List.of(LayerType.UNDERLAYER, LayerType.COLLARED, LayerType.BULKY)
                : List.of(LayerType.OPEN, LayerType.COAT, LayerType.OPEN);
        return types.get(random.nextInt(types.size()));
    }

    private static boolean matchesFilters(Product product, Map<WearAttribute, Set<String>> filters) {
        for (Map.Entry<WearAttribute, Set<String>> filter : filters.entrySet()) {
            Enum<?> value = filter.getKey().read(product);
            if (value == null || !filter.getValue().contains(value.name())) {
                return false;
            }
        }
        return true;
    }

    private static double dot(float[] a, float[] b) {
        double sum = 0;
        for (int i = 0; i < a.length; i++) {
            sum += (double) a[i] * b[i];
        }
        return sum;
    }

    static List<UUID> ids(List<Product> outfit) {
        return new ArrayList<>(outfit.stream().map(Product::getId).toList());
    }
}
