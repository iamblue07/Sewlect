package com.sewlect.outfit.support;

import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.Locale;
import java.util.Set;

public enum ColorFamily {
    NEUTRAL("black", "white", "grey", "gray", "navy", "beige", "cream", "ivory", "tan", "brown", "khaki", "denim",
            "charcoal", "silver", "gold", "taupe", "bronze", "copper", "clear", "nude", "camel", "gunmetal", "caramel"),
    RED("red", "maroon", "burgundy", "crimson", "wine"),
    ORANGE("orange", "rust", "coral", "peach", "apricot", "amber", "terracotta"),
    YELLOW("yellow", "mustard", "lemon"),
    GREEN("green", "olive", "sage", "mint", "emerald"),
    BLUE("blue", "teal", "turquoise", "indigo", "cobalt"),
    PURPLE("purple", "lavender", "violet", "plum", "mauve", "mulberry"),
    PINK("pink", "rose", "blush", "fuchsia", "magenta", "berry", "raspberry");

    private final Set<String> keywords;

    ColorFamily(String... keywords) {
        this.keywords = Set.of(keywords);
    }

    public static Classification classify(String primaryColor) {
        String normalized = primaryColor.strip().toLowerCase(Locale.ROOT);
        List<String> tokens = List.of(normalized.split("[\\s-]+"));
        for (ColorFamily family : values()) {
            if (tokens.stream().anyMatch(family.keywords::contains)) {
                return new Classification(family, normalized);
            }
        }
        return new Classification(null, normalized);
    }

    public record Classification(@Nullable ColorFamily family, String normalizedColor) {

        public boolean sameFamilyAs(Classification other) {
            if (family != null && family == other.family) {
                return true;
            }
            return family == null && other.family == null && normalizedColor.equals(other.normalizedColor);
        }

        public boolean isNeutral() {
            return family == ColorFamily.NEUTRAL;
        }

        public String bucketKey() {
            return family != null ? family.name() : normalizedColor;
        }
    }
}
