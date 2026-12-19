package com.sewlect.outfit.engine;

import com.sewlect.catalog.domain.StartPiece;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.service.ProductSearchService;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.Warmth;
import com.sewlect.outfit.properties.OutfitEngineProperties;
import com.sewlect.outfit.rules.OutfitRules;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Optional;
import java.util.Random;
import java.util.Set;

final class FeedOutfitBuilder implements OutfitBuilder {

    private final AssemblyRequest request;
    private final ProductSearchService productSearchService;
    private final OutfitRules rules;
    private final SlotPicker picker;
    private final BatchVariety variety;
    private final OutfitEngineProperties properties;
    private final Random random;
    private final StartPieceSampler tops;
    private final StartPieceSampler fullBodies;

    FeedOutfitBuilder(AssemblyRequest request, FeedAssembly feed, List<StartPiece> startPool,
                      ProductSearchService productSearchService, OutfitRules rules, SlotPicker picker,
                      BatchVariety variety, OutfitEngineProperties properties, Random random) {
        this.request = request;
        this.productSearchService = productSearchService;
        this.rules = rules;
        this.picker = picker;
        this.variety = variety;
        this.properties = properties;
        this.random = random;
        double preferredProbability = properties.feed().preferredStyleProbability();
        List<StartPiece> pool = feed.preferredStartsOnly()
                ? startPool.stream().filter(piece -> feed.preferredProductIds().contains(piece.id())).toList()
                : startPool;
        this.tops = new StartPieceSampler(startPieces(pool, GarmentRole.TOP, feed.startWarmth()),
                feed.preferredProductIds(), preferredProbability, random);
        this.fullBodies = new StartPieceSampler(startPieces(pool, GarmentRole.FULL_BODY, feed.startWarmth()),
                feed.preferredProductIds(), preferredProbability, random);
    }

    @Override
    public boolean exhausted() {
        return tops.isEmpty() && fullBodies.isEmpty();
    }

    @Override
    public Optional<List<Product>> buildOne() {
        boolean topBottom = random.nextDouble() < properties.topBottomProbability();
        Optional<Product> start = drawStart(topBottom ? tops : fullBodies)
                .or(() -> drawStart(topBottom ? fullBodies : tops));
        if (start.isEmpty()) {
            return Optional.empty();
        }
        List<Product> chosen = new ArrayList<>(List.of(start.get()));
        if (start.get().getGarmentRole() == GarmentRole.TOP && !add(GarmentRole.BOTTOM, chosen)) {
            return Optional.empty();
        }
        if (!add(GarmentRole.FOOTWEAR, chosen)) {
            return Optional.empty();
        }
        if (random.nextDouble() < outerwearProbability(chosen)) {
            add(GarmentRole.OUTERWEAR, chosen);
        }
        if (budgetLeftFor(chosen) && random.nextDouble() < properties.accessoryProbability()) {
            add(GarmentRole.ACCESSORY, chosen);
        }
        return Optional.of(List.copyOf(chosen));
    }

    private Optional<Product> drawStart(StartPieceSampler sampler) {
        return sampler.next(variety::available)
                .flatMap(productSearchService::findById)
                .filter(piece -> rules.allowedFor(piece.getGarmentRole(), List.of(), request.relaxedRules())
                        .admits(piece));
    }

    private boolean add(GarmentRole role, List<Product> chosen) {
        Optional<Product> picked = picker.pick(role, chosen, ReferenceVectors.centroid(chosen));
        picked.ifPresent(chosen::add);
        return picked.isPresent();
    }

    private double outerwearProbability(List<Product> chosen) {
        Warmth core = chosen.stream()
                .filter(piece -> piece.getGarmentRole() != GarmentRole.FOOTWEAR)
                .map(Product::getWarmth)
                .filter(warmth -> warmth != null && warmth != Warmth.ANY)
                .max(Comparator.naturalOrder())
                .orElse(Warmth.LIGHT);
        OutfitEngineProperties.Outerwear outerwear = properties.outerwear();
        return switch (core) {
            case HEAVY -> outerwear.heavy();
            case MEDIUM -> outerwear.medium();
            case LIGHT, ANY -> outerwear.light();
        };
    }

    private boolean budgetLeftFor(List<Product> chosen) {
        BigDecimal spent = chosen.stream()
                .filter(piece -> piece.getGarmentRole() != GarmentRole.OUTERWEAR)
                .map(Product::getBasePrice)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        return request.priceCeiling().compareTo(spent) > 0;
    }

    private static List<StartPiece> startPieces(List<StartPiece> pool, GarmentRole role, Set<Warmth> warmth) {
        return pool.stream()
                .filter(piece -> piece.role() == role)
                .filter(piece -> warmth.isEmpty() || warmth.contains(piece.warmth()))
                .toList();
    }
}
