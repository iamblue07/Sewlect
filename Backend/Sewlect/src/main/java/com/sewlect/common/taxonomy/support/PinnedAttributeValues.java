package com.sewlect.common.taxonomy.support;

import com.sewlect.common.taxonomy.enums.PinnedAttribute;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.util.Collections;
import java.util.EnumMap;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.TreeMap;
import java.util.TreeSet;

@Component
public class PinnedAttributeValues {

    public static final String ETHNIC = CatalogVocabulary.USAGE_ETHNIC;

    private static final Map<PinnedAttribute, String> ETHNIC_WEAR = Map.of(PinnedAttribute.USAGE, ETHNIC);

    private static final Map<String, Map<PinnedAttribute, String>> PINS_BY_ARTICLE_TYPE = Map.ofEntries(
            Map.entry("Kurtas", ETHNIC_WEAR),
            Map.entry("Kurtis", ETHNIC_WEAR),
            Map.entry("Kurta Sets", ETHNIC_WEAR),
            Map.entry("Sarees", ETHNIC_WEAR),
            Map.entry("Lehenga Choli", ETHNIC_WEAR),
            Map.entry("Salwar", ETHNIC_WEAR),
            Map.entry("Salwar and Dupatta", ETHNIC_WEAR),
            Map.entry("Churidar", ETHNIC_WEAR),
            Map.entry("Patiala", ETHNIC_WEAR),
            Map.entry("Dupatta", ETHNIC_WEAR),
            Map.entry("Nehru Jackets", ETHNIC_WEAR)
    );

    private static final Map<PinnedAttribute, Map<String, Set<String>>> ARTICLE_TYPES_BY_PIN = groupByPin();

    public Optional<String> pin(@Nullable String articleType, PinnedAttribute attribute) {
        if (articleType == null) {
            return Optional.empty();
        }
        return Optional.ofNullable(PINS_BY_ARTICLE_TYPE.getOrDefault(articleType, Map.of()).get(attribute));
    }

    public Map<PinnedAttribute, String> pins(@Nullable String articleType) {
        if (articleType == null) {
            return Map.of();
        }
        return PINS_BY_ARTICLE_TYPE.getOrDefault(articleType, Map.of());
    }

    public Map<String, Set<String>> articleTypesByPin(PinnedAttribute attribute) {
        return ARTICLE_TYPES_BY_PIN.getOrDefault(attribute, Map.of());
    }

    public Set<String> pinnedArticleTypes() {
        return Collections.unmodifiableSet(new TreeSet<>(PINS_BY_ARTICLE_TYPE.keySet()));
    }

    private static Map<PinnedAttribute, Map<String, Set<String>>> groupByPin() {
        Map<PinnedAttribute, Map<String, Set<String>>> grouped = new EnumMap<>(PinnedAttribute.class);
        PINS_BY_ARTICLE_TYPE.forEach((articleType, pins) -> pins.forEach((attribute, value) ->
                grouped.computeIfAbsent(attribute, ignored -> new TreeMap<>())
                        .computeIfAbsent(value, ignored -> new TreeSet<>())
                        .add(articleType)));
        grouped.replaceAll((attribute, byValue) -> {
            byValue.replaceAll((value, articleTypes) -> Collections.unmodifiableSet(articleTypes));
            return Collections.unmodifiableMap(byValue);
        });
        return Collections.unmodifiableMap(grouped);
    }
}
