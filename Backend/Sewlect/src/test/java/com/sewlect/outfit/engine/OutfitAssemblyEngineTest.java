package com.sewlect.outfit.engine;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.service.ProductSearchService;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentLength;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.Warmth;
import com.sewlect.outfit.enums.OutfitSource;
import com.sewlect.outfit.enums.RelaxableRule;
import com.sewlect.outfit.properties.OutfitDiversityProperties;
import com.sewlect.outfit.properties.OutfitEngineProperties;
import com.sewlect.outfit.properties.OutfitGenerationProperties;
import com.sewlect.outfit.properties.OutfitScoreProperties;
import com.sewlect.outfit.rules.OutfitRules;
import com.sewlect.outfit.service.OutfitCompatibilityScorer;
import com.sewlect.outfit.service.OutfitPersistenceService.PersistenceCandidate;
import com.sewlect.outfit.support.OutfitItemSetHasher;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.ZoneId;
import java.util.Comparator;
import java.util.EnumMap;
import java.util.EnumSet;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.within;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;

@ExtendWith(MockitoExtension.class)
class OutfitAssemblyEngineTest {

    private static final Set<String> ALL_GENDERS = Set.of("Men", "Women", "Unisex");
    private static final Set<String> MEN = Set.of("Men", "Unisex");
    private static final BigDecimal CEILING = new BigDecimal("200");
    private static final int MIN_DIFFERING = 2;
    private static final int MAX_REPETITIONS = 2;
    private static final int MAX_ATTEMPTS = 400;

    @Mock
    private ProductSearchService productSearchService;

    private final OutfitRules rules = new OutfitRules();
    private InMemoryCatalog catalog;
    private OutfitAssemblyEngine engine;

    @BeforeEach
    void setUp() {
        catalog = InMemoryCatalog.generate(120, 17);
        lenient().when(productSearchService.findSlotCandidates(any()))
                .thenAnswer(invocation -> catalog.findSlotCandidates(invocation.getArgument(0)));
        lenient().when(productSearchService.findStartPieces(any(), any(), any()))
                .thenAnswer(invocation -> catalog.findStartPieces(invocation.getArgument(0),
                        invocation.getArgument(1), invocation.getArgument(2)));
        lenient().when(productSearchService.findById(any()))
                .thenAnswer(invocation -> catalog.findById(invocation.getArgument(0)));
        OutfitEngineProperties properties = new OutfitEngineProperties(0.7,
                new OutfitEngineProperties.Outerwear(0.1, 0.5, 0.9), 0.4, 40, MIN_DIFFERING,
                new OutfitEngineProperties.Feed(8, 0.05, 0.8, 200, 300, 4),
                new OutfitEngineProperties.Search(5, 0.03, 0.6),
                new OutfitEngineProperties.Season(ZoneId.of("Europe/Bucharest"), List.of(12, 1, 2),
                        List.of(6, 7, 8)));
        OutfitCompatibilityScorer scorer = new OutfitCompatibilityScorer(new OutfitScoreProperties(
                new OutfitScoreProperties.Weights(0.45, 0.20, 0.15, 0.10, 0.10), 0.92, 0.6));
        engine = new OutfitAssemblyEngine(new CompatibleSlotSearch(productSearchService), productSearchService, rules,
                scorer, new OutfitItemSetHasher(), properties,
                new OutfitGenerationProperties(50, MAX_ATTEMPTS, new BigDecimal("0.10")),
                new OutfitDiversityProperties(MAX_REPETITIONS), new Random(5));
    }

    @Test
    void feed_buildsAFullBatchOfWellFormedOutfitsThatKeepEveryRule() {
        AssemblyResult result = engine.assemble(feed(MEN, Set.of(), FeedHistory.NONE, 30));

        assertThat(result.outfits()).hasSize(30);
        assertThat(result.stats().attempts()).isLessThanOrEqualTo(MAX_ATTEMPTS);
        for (PersistenceCandidate candidate : result.outfits()) {
            List<Product> outfit = candidate.products();
            assertThat(rules.passes(outfit, Set.of())).as("rules for %s", outfit).isTrue();
            assertThat(candidate.source()).isEqualTo(OutfitSource.PROFILE_GENERATED);
            assertThat(outfit).allSatisfy(piece -> assertThat(MEN).contains(piece.getGender()));
            assertThat(shapeOf(outfit)).isIn(Shape.TOP_BOTTOM, Shape.FULL_BODY);
            assertThat(candidate.breakdown().finalScore()).isNotNull();
        }
    }

    @Test
    void feed_everyOutfitHasEnoughPiecesNotInAnEarlierOneAndNoPieceRepeatsTooOften() {
        List<PersistenceCandidate> outfits = engine.assemble(feed(ALL_GENDERS, Set.of(), FeedHistory.NONE, 40))
                .outfits();

        for (int i = 0; i < outfits.size(); i++) {
            for (int j = i + 1; j < outfits.size(); j++) {
                assertThat(differing(outfits.get(j).products(), outfits.get(i).products()))
                        .isGreaterThanOrEqualTo(MIN_DIFFERING);
            }
        }
        assertThat(uses(outfits).values()).allSatisfy(count -> assertThat(count).isLessThanOrEqualTo(MAX_REPETITIONS));
    }

    @Test
    void feed_startsFromAWideSpreadOfArticleTypesAndColours() {
        List<PersistenceCandidate> outfits = engine.assemble(feed(ALL_GENDERS, Set.of(), FeedHistory.NONE, 30))
                .outfits();

        Set<String> startTypes = outfits.stream().map(candidate -> candidate.products().getFirst().getArticleType())
                .collect(Collectors.toSet());
        Set<String> startColours = outfits.stream().map(candidate -> candidate.products().getFirst().getPrimaryColor())
                .collect(Collectors.toSet());
        assertThat(startTypes).hasSizeGreaterThanOrEqualTo(5);
        assertThat(startColours).hasSizeGreaterThanOrEqualTo(6);
    }

    @Test
    void feed_matchingTheSeason_startsOnlyFromPiecesOfTheSeasonsWarmth() {
        List<PersistenceCandidate> outfits = engine.assemble(feed(ALL_GENDERS, EnumSet.of(Warmth.LIGHT),
                FeedHistory.NONE, 20)).outfits();

        assertThat(outfits).isNotEmpty();
        assertThat(outfits).allSatisfy(candidate ->
                assertThat(candidate.products().getFirst().getWarmth()).isEqualTo(Warmth.LIGHT));
        assertThat(outfits).allSatisfy(candidate -> assertThat(candidate.products())
                .noneMatch(piece -> piece.getWarmth() == Warmth.HEAVY));
    }

    @Test
    void feed_addsOuterwearAtTheConfiguredRateForTheOutfitsCoreWarmth() {
        Map<Warmth, int[]> byCore = new EnumMap<>(Warmth.class);
        for (int batch = 0; batch < 10; batch++) {
            for (PersistenceCandidate candidate : engine.assemble(feed(ALL_GENDERS, Set.of(), FeedHistory.NONE, 50))
                    .outfits()) {
                int[] counts = byCore.computeIfAbsent(coreWarmth(candidate.products()), warmth -> new int[2]);
                counts[0]++;
                if (candidate.products().stream().anyMatch(piece -> piece.getGarmentRole() == GarmentRole.OUTERWEAR)) {
                    counts[1]++;
                }
            }
        }

        assertThat(byCore.values().stream().mapToInt(counts -> counts[0]).sum()).isGreaterThanOrEqualTo(450);
        Map<Warmth, Double> configured = Map.of(Warmth.LIGHT, 0.1, Warmth.MEDIUM, 0.5, Warmth.HEAVY, 0.9);
        assertThat(byCore).containsKeys(Warmth.LIGHT, Warmth.MEDIUM, Warmth.HEAVY);
        byCore.forEach((core, counts) -> assertThat((double) counts[1] / counts[0]).as("outerwear rate for %s", core)
                .isCloseTo(configured.get(core), within(0.10)));
    }

    @Test
    void feed_notMatchingTheSeason_startsFromEveryWarmth() {
        Set<Warmth> startWarmth = engine.assemble(feed(ALL_GENDERS, Set.of(), FeedHistory.NONE, 50)).outfits()
                .stream().map(candidate -> candidate.products().getFirst().getWarmth())
                .collect(Collectors.toSet());

        assertThat(startWarmth).contains(Warmth.LIGHT, Warmth.MEDIUM, Warmth.HEAVY);
    }

    @Test
    void feed_neverUsesPiecesAlreadyShownTooOftenOrRebuildsARecentOutfit() {
        AssemblyResult first = engine.assemble(feed(ALL_GENDERS, Set.of(), FeedHistory.NONE, 20));
        List<Set<UUID>> recent = first.outfits().stream()
                .map(candidate -> Set.copyOf(InMemoryCatalog.ids(candidate.products())))
                .toList();
        Map<UUID, Integer> overexposed = new HashMap<>();
        catalog.all().stream().filter(piece -> piece.getGarmentRole() == GarmentRole.FOOTWEAR).limit(60)
                .forEach(piece -> overexposed.put(piece.getId(), 4));

        List<PersistenceCandidate> second = engine.assemble(feed(ALL_GENDERS, Set.of(),
                new FeedHistory(recent, overexposed), 20)).outfits();

        assertThat(second).isNotEmpty();
        for (PersistenceCandidate candidate : second) {
            List<UUID> ids = InMemoryCatalog.ids(candidate.products());
            assertThat(ids).doesNotContainAnyElementsOf(overexposed.keySet());
            assertThat(recent).allSatisfy(set -> assertThat(ids.stream().filter(id -> !set.contains(id)).count())
                    .isGreaterThanOrEqualTo(MIN_DIFFERING));
        }
    }

    @Test
    void feed_anEmptyCatalogue_stopsAtOnceWithNothingBuilt() {
        catalog.clear();

        AssemblyResult result = engine.assemble(feed(ALL_GENDERS, Set.of(), FeedHistory.NONE, 20));

        assertThat(result.outfits()).isEmpty();
        assertThat(result.stats().attempts()).isZero();
        verify(productSearchService, never()).findSlotCandidates(any());
    }

    @Test
    void search_splitsTheBatchBetweenTheBlueprints() {
        AssemblyResult result = engine.assemble(AssemblyRequest.forSearch(ALL_GENDERS, CEILING, 10,
                List.of(topBottomPlan(), fullBodyPlan()), Set.of()));

        assertThat(result.outfits()).hasSize(10);
        assertThat(result.outfits()).allSatisfy(candidate ->
                assertThat(candidate.source()).isEqualTo(OutfitSource.AI_PROMPT));
        Map<Shape, Long> shapes = result.outfits().stream()
                .collect(Collectors.groupingBy(candidate -> shapeOf(candidate.products()), Collectors.counting()));
        assertThat(shapes).containsEntry(Shape.TOP_BOTTOM, 5L).containsEntry(Shape.FULL_BODY, 5L);
    }

    @Test
    void search_aBlueprintThatRunsShort_leavesItsShareToTheOthers() {
        catalog.all().stream().filter(piece -> piece.getGarmentRole() == GarmentRole.FULL_BODY).skip(1).toList()
                .forEach(catalog.all()::remove);

        AssemblyResult result = engine.assemble(AssemblyRequest.forSearch(ALL_GENDERS, CEILING, 10,
                List.of(fullBodyPlan(), topBottomPlan()), Set.of()));

        Map<Shape, Long> shapes = result.outfits().stream()
                .collect(Collectors.groupingBy(candidate -> shapeOf(candidate.products()), Collectors.counting()));
        assertThat(result.outfits()).hasSize(10);
        assertThat(shapes.getOrDefault(Shape.FULL_BODY, 0L)).isLessThanOrEqualTo(MAX_REPETITIONS);
        assertThat(shapes.get(Shape.TOP_BOTTOM)).isGreaterThanOrEqualTo(8L);
    }

    @Test
    void search_putsTheClosestPiecesToTheDescriptionFirst() {
        float[] description = catalog.all().stream().filter(piece -> piece.getGarmentRole() == GarmentRole.TOP)
                .findFirst().orElseThrow().getTextEmbedding();
        List<PlannedSlot> plan = List.of(new PlannedSlot(GarmentRole.TOP, description),
                new PlannedSlot(GarmentRole.BOTTOM, InMemoryCatalog.unitVector(new Random(2))),
                new PlannedSlot(GarmentRole.FOOTWEAR, InMemoryCatalog.unitVector(new Random(3))));

        List<PersistenceCandidate> outfits = engine.assemble(AssemblyRequest.forSearch(ALL_GENDERS, CEILING, 5,
                List.of(plan), Set.of())).outfits();

        double closest = catalog.all().stream().filter(piece -> piece.getGarmentRole() == GarmentRole.TOP)
                .mapToDouble(piece -> dot(description, piece.getTextEmbedding()))
                .sorted().skip(Math.max(0, countTops() - 10)).findFirst().orElseThrow();
        assertThat(outfits).isNotEmpty();
        assertThat(outfits).allSatisfy(candidate -> assertThat(dot(description,
                candidate.products().getFirst().getTextEmbedding())).isGreaterThanOrEqualTo(closest));
    }

    @Test
    void search_waivingWarmth_allowsAHeavyPieceWithALightOne() {
        catalog.clear();
        catalog.add(InMemoryCatalog.piece(GarmentRole.TOP, "Tshirts").warmth(Warmth.LIGHT).build(), UUID.randomUUID());
        catalog.add(InMemoryCatalog.piece(GarmentRole.BOTTOM, "Shorts").warmth(Warmth.LIGHT).build(),
                UUID.randomUUID());
        catalog.add(InMemoryCatalog.piece(GarmentRole.FOOTWEAR, "Boots").warmth(Warmth.HEAVY).build(),
                UUID.randomUUID());
        List<List<PlannedSlot>> plans = List.of(topBottomPlan());

        AssemblyResult strict = engine.assemble(AssemblyRequest.forSearch(ALL_GENDERS, CEILING, 1, plans, Set.of()));
        AssemblyResult relaxed = engine.assemble(AssemblyRequest.forSearch(ALL_GENDERS, CEILING, 1, plans,
                Set.of(RelaxableRule.WARMTH)));

        assertThat(strict.outfits()).isEmpty();
        assertThat(strict.stats().emptySlotQueries()).isPositive();
        assertThat(relaxed.outfits()).singleElement().satisfies(candidate ->
                assertThat(candidate.products()).hasSize(3));
    }

    @Test
    void search_waivingFormality_letsABlazerJoinShorts() {
        catalog.clear();
        catalog.add(InMemoryCatalog.piece(GarmentRole.TOP, "Shirts").formalityLevel(FormalityLevel.SMART).build(),
                UUID.randomUUID());
        catalog.add(InMemoryCatalog.piece(GarmentRole.BOTTOM, "Shorts").garmentLength(GarmentLength.SHORT)
                .warmth(Warmth.LIGHT).formalityLevel(FormalityLevel.CASUAL).build(), UUID.randomUUID());
        catalog.add(InMemoryCatalog.piece(GarmentRole.FOOTWEAR, "Formal Shoes").formalityLevel(FormalityLevel.SMART)
                .build(), UUID.randomUUID());
        catalog.add(InMemoryCatalog.piece(GarmentRole.OUTERWEAR, "Blazers").formalityLevel(FormalityLevel.FORMAL)
                .warmth(Warmth.LIGHT).build(), UUID.randomUUID());
        List<List<PlannedSlot>> plans = List.of(List.of(
                new PlannedSlot(GarmentRole.OUTERWEAR, InMemoryCatalog.unitVector(new Random(16))),
                new PlannedSlot(GarmentRole.TOP, InMemoryCatalog.unitVector(new Random(12))),
                new PlannedSlot(GarmentRole.BOTTOM, InMemoryCatalog.unitVector(new Random(13))),
                new PlannedSlot(GarmentRole.FOOTWEAR, InMemoryCatalog.unitVector(new Random(11)))));

        AssemblyResult strict = engine.assemble(AssemblyRequest.forSearch(ALL_GENDERS, CEILING, 1, plans, Set.of()));
        AssemblyResult relaxed = engine.assemble(AssemblyRequest.forSearch(ALL_GENDERS, CEILING, 1, plans,
                Set.of(RelaxableRule.FORMALITY)));

        assertThat(strict.outfits()).singleElement().satisfies(candidate -> assertThat(candidate.products())
                .extracting(Product::getArticleType).contains("Shorts").doesNotContain("Blazers"));
        assertThat(relaxed.outfits()).singleElement().satisfies(candidate -> assertThat(candidate.products())
                .extracting(Product::getArticleType).contains("Shorts", "Blazers"));
    }

    @Test
    void feed_startsOnlyFromThePreferredPieces_neverFallsBackToTheRest() {
        Set<UUID> preferred = catalog.all().stream()
                .filter(piece -> piece.getGarmentRole() == GarmentRole.TOP)
                .limit(3)
                .map(Product::getId)
                .collect(Collectors.toSet());

        List<PersistenceCandidate> outfits = engine.assemble(AssemblyRequest.forFeed(ALL_GENDERS, CEILING, 20,
                new FeedAssembly(UUID.randomUUID(), preferred, true, Set.of(), FeedHistory.NONE, List.of())))
                .outfits();

        assertThat(outfits).isNotEmpty().hasSizeLessThanOrEqualTo(preferred.size() * MAX_REPETITIONS);
        assertThat(outfits).allSatisfy(candidate -> assertThat(candidate.products())
                .extracting(Product::getId).containsAnyElementsOf(preferred));
    }

    @Test
    void feed_outfitsAlreadyBuiltInThisBatchCountForDifferenceAndRepetition() {
        List<PersistenceCandidate> first = engine.assemble(feed(ALL_GENDERS, Set.of(), FeedHistory.NONE, 20))
                .outfits();
        List<Set<UUID>> built = first.stream()
                .map(candidate -> candidate.products().stream().map(Product::getId).collect(Collectors.toSet()))
                .toList();

        List<PersistenceCandidate> second = engine.assemble(AssemblyRequest.forFeed(ALL_GENDERS, CEILING, 20,
                new FeedAssembly(UUID.randomUUID(), Set.of(), false, Set.of(), FeedHistory.NONE, built))).outfits();

        assertThat(second).isNotEmpty();
        for (PersistenceCandidate candidate : second) {
            for (PersistenceCandidate earlier : first) {
                assertThat(differing(candidate.products(), earlier.products()))
                        .isGreaterThanOrEqualTo(MIN_DIFFERING);
            }
        }
        List<PersistenceCandidate> both = Stream.concat(first.stream(), second.stream()).toList();
        assertThat(uses(both).values()).allSatisfy(count -> assertThat(count).isLessThanOrEqualTo(MAX_REPETITIONS));
    }

    @Test
    void search_noBlueprints_buildsNothing() {
        AssemblyResult result = engine.assemble(AssemblyRequest.forSearch(ALL_GENDERS, CEILING, 10, List.of(),
                Set.of()));

        assertThat(result.outfits()).isEmpty();
        verify(productSearchService, never()).findSlotCandidates(any());
    }

    private AssemblyRequest feed(Set<String> genders, Set<Warmth> startWarmth, FeedHistory history, int batchSize) {
        return AssemblyRequest.forFeed(genders, CEILING, batchSize,
                new FeedAssembly(UUID.randomUUID(), Set.of(), false, startWarmth, history, List.of()));
    }

    private static List<PlannedSlot> topBottomPlan() {
        return List.of(new PlannedSlot(GarmentRole.FOOTWEAR, InMemoryCatalog.unitVector(new Random(11))),
                new PlannedSlot(GarmentRole.TOP, InMemoryCatalog.unitVector(new Random(12))),
                new PlannedSlot(GarmentRole.BOTTOM, InMemoryCatalog.unitVector(new Random(13))));
    }

    private static List<PlannedSlot> fullBodyPlan() {
        return List.of(new PlannedSlot(GarmentRole.FULL_BODY, InMemoryCatalog.unitVector(new Random(14))),
                new PlannedSlot(GarmentRole.FOOTWEAR, InMemoryCatalog.unitVector(new Random(15))));
    }

    private long countTops() {
        return catalog.all().stream().filter(piece -> piece.getGarmentRole() == GarmentRole.TOP).count();
    }

    private static Shape shapeOf(List<Product> outfit) {
        Map<GarmentRole, Long> roles = outfit.stream()
                .collect(Collectors.groupingBy(Product::getGarmentRole, Collectors.counting()));
        boolean optionalPartsOnce = roles.getOrDefault(GarmentRole.OUTERWEAR, 0L) <= 1
                && roles.getOrDefault(GarmentRole.ACCESSORY, 0L) <= 1
                && roles.getOrDefault(GarmentRole.FOOTWEAR, 0L) == 1;
        if (!optionalPartsOnce) {
            return Shape.INVALID;
        }
        if (roles.getOrDefault(GarmentRole.TOP, 0L) == 1 && roles.getOrDefault(GarmentRole.BOTTOM, 0L) == 1
                && !roles.containsKey(GarmentRole.FULL_BODY)) {
            return Shape.TOP_BOTTOM;
        }
        if (roles.getOrDefault(GarmentRole.FULL_BODY, 0L) == 1 && !roles.containsKey(GarmentRole.TOP)
                && !roles.containsKey(GarmentRole.BOTTOM)) {
            return Shape.FULL_BODY;
        }
        return Shape.INVALID;
    }

    private static Warmth coreWarmth(List<Product> outfit) {
        return outfit.stream()
                .filter(piece -> piece.getGarmentRole() != GarmentRole.FOOTWEAR
                        && piece.getGarmentRole() != GarmentRole.OUTERWEAR
                        && piece.getGarmentRole() != GarmentRole.ACCESSORY)
                .map(Product::getWarmth)
                .max(Comparator.naturalOrder())
                .orElseThrow();
    }

    private static long differing(List<Product> first, List<Product> second) {
        Set<UUID> other = Set.copyOf(InMemoryCatalog.ids(second));
        return first.stream().filter(piece -> !other.contains(piece.getId())).count();
    }

    private static Map<UUID, Integer> uses(List<PersistenceCandidate> outfits) {
        Map<UUID, Integer> uses = new HashMap<>();
        outfits.forEach(candidate -> candidate.products()
                .forEach(piece -> uses.merge(piece.getId(), 1, Integer::sum)));
        return uses;
    }

    private static double dot(float[] a, float[] b) {
        double sum = 0;
        for (int i = 0; i < a.length; i++) {
            sum += (double) a[i] * b[i];
        }
        return sum;
    }

    private enum Shape {
        TOP_BOTTOM,
        FULL_BODY,
        INVALID
    }
}
