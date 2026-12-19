package com.sewlect.outfit.engine;

import com.sewlect.catalog.domain.StartPiece;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.service.ProductSearchService;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.outfit.properties.OutfitDiversityProperties;
import com.sewlect.outfit.properties.OutfitEngineProperties;
import com.sewlect.outfit.properties.OutfitGenerationProperties;
import com.sewlect.outfit.rules.OutfitRules;
import com.sewlect.outfit.service.OutfitCompatibilityScorer;
import com.sewlect.outfit.service.OutfitPersistenceService.PersistenceCandidate;
import com.sewlect.outfit.support.OutfitItemSetHasher;
import lombok.AllArgsConstructor;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.EnumSet;
import java.util.List;
import java.util.Random;
import java.util.Set;
import java.util.UUID;

@Service
@AllArgsConstructor
@EnableConfigurationProperties({OutfitEngineProperties.class, OutfitGenerationProperties.class,
        OutfitDiversityProperties.class})
public class OutfitAssemblyEngine {

    private static final Set<GarmentRole> START_ROLES = EnumSet.of(GarmentRole.TOP, GarmentRole.FULL_BODY);

    private final CompatibleSlotSearch slotSearch;
    private final ProductSearchService productSearchService;
    private final OutfitRules rules;
    private final OutfitCompatibilityScorer scorer;
    private final OutfitItemSetHasher itemSetHasher;
    private final OutfitEngineProperties properties;
    private final OutfitGenerationProperties generationProperties;
    private final OutfitDiversityProperties diversityProperties;
    private final Random random;

    public AssemblyResult assemble(AssemblyRequest request) {
        Run run = new Run(request, variety(request), new AssemblyCounters());
        SlotPicker.PickingSettings settings = pickingSettings(request.variety());
        SlotCandidateCache candidates = new SlotCandidateCache(slotSearch, request, run.variety(),
                settings.candidatesPerSlot(), settings.topK());
        SlotPicker picker = new SlotPicker(request, candidates, rules, scorer, run.counters(), settings, random);
        FeedAssembly feed = request.feed();
        if (feed != null) {
            fill(feedBuilder(request, feed, picker, run.variety()), request.batchSize(),
                    generationProperties.maxGenerationAttempts(), run);
        } else {
            fillPlans(request, picker, run);
        }
        return new AssemblyResult(run.outfits(), run.counters().stats());
    }

    private FeedOutfitBuilder feedBuilder(AssemblyRequest request, FeedAssembly feed, SlotPicker picker,
                                          BatchVariety variety) {
        List<StartPiece> startPool = productSearchService.findStartPieces(START_ROLES, request.genders(),
                request.priceCeiling());
        return new FeedOutfitBuilder(request, feed, startPool, productSearchService, rules, picker, variety,
                properties, random);
    }

    private void fillPlans(AssemblyRequest request, SlotPicker picker, Run run) {
        List<List<PlannedSlot>> plans = request.plans();
        if (plans.isEmpty()) {
            return;
        }
        int attemptsPerPlan = Math.max(1, generationProperties.maxGenerationAttempts() / plans.size());
        List<PlanRun> planRuns = plans.stream()
                .map(plan -> new PlanRun(new PlannedOutfitBuilder(plan, picker,
                        properties.search().descriptionWeight()), attemptsPerPlan))
                .toList();
        int share = request.batchSize() / plans.size();
        int remainder = request.batchSize() % plans.size();
        int carried = 0;
        for (int index = 0; index < planRuns.size(); index++) {
            int target = share + (index < remainder ? 1 : 0) + carried;
            carried = target - fill(planRuns.get(index), target, run);
        }
        for (PlanRun planRun : planRuns) {
            int missing = request.batchSize() - run.outfits().size();
            if (missing <= 0) {
                return;
            }
            fill(planRun, missing, run);
        }
    }

    private int fill(PlanRun planRun, int target, Run run) {
        int before = run.outfits().size();
        int attemptsUsed = fill(planRun.builder(), target, planRun.attemptsLeft(), run);
        planRun.spend(attemptsUsed);
        return run.outfits().size() - before;
    }

    private int fill(OutfitBuilder builder, int target, int attemptBudget, Run run) {
        int built = 0;
        int attempts = 0;
        while (built < target && attempts < attemptBudget && !builder.exhausted()) {
            attempts++;
            run.counters().attempt();
            if (builder.buildOne().filter(outfit -> accept(outfit, run)).isPresent()) {
                built++;
            }
        }
        return attempts;
    }

    private boolean accept(List<Product> outfit, Run run) {
        if (!rules.passes(outfit, run.request().relaxedRules())) {
            run.counters().ruleFailure();
            return false;
        }
        List<UUID> productIds = outfit.stream().map(Product::getId).toList();
        if (!run.variety().differsEnough(productIds)) {
            run.counters().differenceFailure();
            return false;
        }
        run.variety().record(productIds);
        run.outfits().add(new PersistenceCandidate(outfit, scorer.score(outfit), itemSetHasher.hash(outfit),
                run.request().source()));
        return true;
    }

    private BatchVariety variety(AssemblyRequest request) {
        int exposureMax = request.variety() == VarietyProfile.FEED
                ? properties.feed().exposureMax()
                : Integer.MAX_VALUE;
        BatchVariety variety = new BatchVariety(request.history(), properties.minDifferingPieces(),
                diversityProperties.maxProductRepetitions(), exposureMax);
        FeedAssembly feed = request.feed();
        if (feed != null) {
            feed.batchItemSets().forEach(variety::record);
        }
        return variety;
    }

    private SlotPicker.PickingSettings pickingSettings(VarietyProfile variety) {
        return variety == VarietyProfile.FEED
                ? new SlotPicker.PickingSettings(properties.candidatesPerSlot(), properties.feed().topK(),
                properties.feed().temperature())
                : new SlotPicker.PickingSettings(properties.candidatesPerSlot(), properties.search().topK(),
                properties.search().temperature());
    }

    private record Run(AssemblyRequest request, BatchVariety variety, AssemblyCounters counters,
                       List<PersistenceCandidate> outfits) {

        Run(AssemblyRequest request, BatchVariety variety, AssemblyCounters counters) {
            this(request, variety, counters, new ArrayList<>());
        }
    }

    private static final class PlanRun {

        private final PlannedOutfitBuilder builder;
        private int attemptsLeft;

        PlanRun(PlannedOutfitBuilder builder, int attemptsLeft) {
            this.builder = builder;
            this.attemptsLeft = attemptsLeft;
        }

        PlannedOutfitBuilder builder() {
            return builder;
        }

        int attemptsLeft() {
            return attemptsLeft;
        }

        void spend(int attempts) {
            attemptsLeft -= attempts;
        }
    }
}
