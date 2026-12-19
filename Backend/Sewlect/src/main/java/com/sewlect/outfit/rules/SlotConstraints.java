package com.sewlect.outfit.rules;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import org.jspecify.annotations.Nullable;

import java.util.ArrayList;
import java.util.Collections;
import java.util.EnumMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

public final class SlotConstraints {

    private final GarmentRole role;
    private final boolean blocked;
    private final Map<WearAttribute, Set<Enum<?>>> allowed;
    private final Set<Map<WearAttribute, Enum<?>>> excludedCombinations;

    private SlotConstraints(GarmentRole role, boolean blocked, Map<WearAttribute, Set<Enum<?>>> allowed,
                            Set<Map<WearAttribute, Enum<?>>> excludedCombinations) {
        this.role = role;
        this.blocked = blocked;
        this.allowed = allowed;
        this.excludedCombinations = excludedCombinations;
    }

    public static Builder builder(GarmentRole role) {
        return new Builder(role);
    }

    public GarmentRole role() {
        return role;
    }

    public boolean blocked() {
        return blocked;
    }

    public Set<Enum<?>> allowed(WearAttribute attribute) {
        return allowed.getOrDefault(attribute, Set.of());
    }

    public Map<WearAttribute, Set<String>> queryFilters() {
        Map<WearAttribute, Set<String>> filters = new EnumMap<>(WearAttribute.class);
        allowed.forEach((attribute, values) ->
                filters.put(attribute, values.stream().map(Enum::name).collect(Collectors.toUnmodifiableSet())));
        return Collections.unmodifiableMap(filters);
    }

    public boolean admits(Product product) {
        if (blocked || product.getGarmentRole() != role) {
            return false;
        }
        for (Map.Entry<WearAttribute, Set<Enum<?>>> restriction : allowed.entrySet()) {
            Enum<?> value = restriction.getKey().read(product);
            if (value == null || !restriction.getValue().contains(value)) {
                return false;
            }
        }
        return excludedCombinations.stream().noneMatch(combination -> matchesAll(product, combination));
    }

    @Override
    public boolean equals(@Nullable Object other) {
        return this == other || (other instanceof SlotConstraints constraints && role == constraints.role
                && blocked == constraints.blocked && allowed.equals(constraints.allowed)
                && excludedCombinations.equals(constraints.excludedCombinations));
    }

    @Override
    public int hashCode() {
        return Objects.hash(role, blocked, allowed, excludedCombinations);
    }

    private static boolean matchesAll(Product product, Map<WearAttribute, Enum<?>> combination) {
        return combination.entrySet().stream()
                .allMatch(fact -> fact.getValue() == fact.getKey().read(product));
    }

    public static final class Builder {

        private final GarmentRole role;
        private final Map<WearAttribute, Set<Enum<?>>> options = new EnumMap<>(WearAttribute.class);
        private final Map<WearAttribute, Set<Enum<?>>> remaining = new EnumMap<>(WearAttribute.class);
        private final List<Map<WearAttribute, Enum<?>>> excludedCombinations = new ArrayList<>();
        private boolean blocked;

        private Builder(GarmentRole role) {
            this.role = role;
            for (WearAttribute attribute : WearAttribute.values()) {
                if (attribute.appliesTo(role)) {
                    options.put(attribute, Set.copyOf(attribute.options(role)));
                    remaining.put(attribute, new LinkedHashSet<>(attribute.options(role)));
                }
            }
        }

        public Builder only(WearAttribute attribute, Enum<?>... values) {
            Set<Enum<?>> current = remaining.get(attribute);
            if (current != null) {
                current.retainAll(Set.of(values));
            }
            return this;
        }

        public Builder exclude(WearAttribute attribute, Enum<?> value) {
            Set<Enum<?>> current = remaining.get(attribute);
            if (current != null) {
                current.remove(value);
            }
            return this;
        }

        public Builder excludeTogether(WearAttribute first, Enum<?> firstValue, WearAttribute second,
                                       Enum<?> secondValue) {
            if (remaining.containsKey(first) && remaining.containsKey(second)) {
                Map<WearAttribute, Enum<?>> combination = new EnumMap<>(WearAttribute.class);
                combination.put(first, firstValue);
                combination.put(second, secondValue);
                excludedCombinations.add(Collections.unmodifiableMap(combination));
            }
            return this;
        }

        public Builder block() {
            blocked = true;
            return this;
        }

        public SlotConstraints build() {
            Map<WearAttribute, Set<Enum<?>>> restricted = new EnumMap<>(WearAttribute.class);
            boolean nothingAllowed = blocked;
            for (Map.Entry<WearAttribute, Set<Enum<?>>> entry : remaining.entrySet()) {
                if (entry.getValue().isEmpty()) {
                    nothingAllowed = true;
                } else if (!entry.getValue().equals(options.get(entry.getKey()))) {
                    restricted.put(entry.getKey(), Set.copyOf(entry.getValue()));
                }
            }
            return new SlotConstraints(role, nothingAllowed, Collections.unmodifiableMap(restricted),
                    Set.copyOf(excludedCombinations));
        }
    }
}
