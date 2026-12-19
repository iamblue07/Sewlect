package com.sewlect.outfit.rules;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.outfit.enums.RelaxableRule;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.EnumSet;
import java.util.List;
import java.util.Random;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class OutfitRulesPropertyTest {

    private static final int REQUIRED_ADMITTED_CASES = 10_000;
    private static final int MAX_ITERATIONS = 2_000_000;
    private static final double NULL_FACT_PROBABILITY = 0.05;

    private OutfitRules rules;
    private Random random;

    @BeforeEach
    void setUp() {
        rules = new OutfitRules();
        random = new Random(20261218L);
    }

    @Test
    void aCandidateInsideAllowedForKeepsAValidOutfitValid() {
        int admitted = 0;
        int blocked = 0;
        for (int iteration = 0; iteration < MAX_ITERATIONS && admitted < REQUIRED_ADMITTED_CASES; iteration++) {
            List<GarmentRole> roles = new ArrayList<>(Arrays.asList(GarmentRole.values()));
            Collections.shuffle(roles, random);
            int chosenCount = random.nextInt(roles.size());
            List<Product> chosen = new ArrayList<>();
            for (GarmentRole role : roles.subList(0, chosenCount)) {
                chosen.add(randomPiece(role, null));
            }
            Set<RelaxableRule> relaxed = randomRelaxation();
            if (!rules.passes(chosen, relaxed)) {
                continue;
            }
            GarmentRole slotRole = roles.get(chosenCount);
            SlotConstraints constraints = rules.allowedFor(slotRole, chosen, relaxed);
            if (constraints.blocked()) {
                blocked++;
                continue;
            }
            Product candidate = randomPiece(slotRole, random.nextBoolean() ? constraints : null);
            if (!constraints.admits(candidate)) {
                continue;
            }
            admitted++;
            List<Product> outfit = new ArrayList<>(chosen);
            outfit.add(candidate);
            assertThat(rules.check(outfit, relaxed))
                    .as("chosen %s + candidate %s relaxed %s", describe(chosen), describe(List.of(candidate)), relaxed)
                    .isEmpty();
        }
        assertThat(admitted).isGreaterThanOrEqualTo(REQUIRED_ADMITTED_CASES);
        assertThat(blocked).isPositive();
    }

    private Set<RelaxableRule> randomRelaxation() {
        Set<RelaxableRule> relaxed = EnumSet.noneOf(RelaxableRule.class);
        for (RelaxableRule rule : RelaxableRule.values()) {
            if (random.nextInt(4) == 0) {
                relaxed.add(rule);
            }
        }
        return relaxed;
    }

    private Product randomPiece(GarmentRole role, SlotConstraints constraints) {
        Product piece = Product.builder().id(UUID.randomUUID()).garmentRole(role).build();
        for (WearAttribute attribute : WearAttribute.values()) {
            if (!attribute.appliesTo(role) || random.nextDouble() < NULL_FACT_PROBABILITY) {
                continue;
            }
            List<? extends Enum<?>> options = constraints != null && !constraints.allowed(attribute).isEmpty()
                    ? List.copyOf(constraints.allowed(attribute))
                    : attribute.options(role);
            attribute.write(piece, options.get(random.nextInt(options.size())));
        }
        return piece;
    }

    private static String describe(List<Product> pieces) {
        List<String> descriptions = new ArrayList<>();
        for (Product piece : pieces) {
            StringBuilder description = new StringBuilder(piece.getGarmentRole().name()).append('{');
            for (WearAttribute attribute : WearAttribute.values()) {
                if (attribute.read(piece) != null) {
                    description.append(attribute.key()).append('=').append(attribute.read(piece)).append(' ');
                }
            }
            descriptions.add(description.append('}').toString());
        }
        return descriptions.toString();
    }
}
