package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.domain.WearProfileOutcome;
import com.sewlect.catalog.domain.WearProfileSubject;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.catalog.enums.WearProfileMode;
import com.sewlect.catalog.enums.WearSource;
import com.sewlect.catalog.properties.CatalogWearProfileProperties;
import com.sewlect.catalog.repository.ProductEmbeddingColumnRepository;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.service.WearProfilePersistenceService;
import com.sewlect.catalog.service.WearProfileService;
import com.sewlect.catalog.support.WearProfileMetaCodec;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.ai.service.DecisionModelClient;
import com.sewlect.common.job.domain.ChunkPlan;
import com.sewlect.common.job.domain.ChunkResult;
import com.sewlect.common.job.domain.JobAvailability;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import com.sewlect.common.job.support.ChunkedJobRunner;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.time.LocalDateTime;
import java.time.format.DateTimeParseException;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.function.Function;

@Slf4j
@Component
@AllArgsConstructor
public class WearProfileJobHandler implements JobHandler {

    // The job type is stored with every job and sent by the admin app, so it is part of the contract.
    public static final String TYPE = "WEAR_PROFILE";
    // Summary keys are part of the job API: stored results and the admin app read them by name.
    public static final String PROFILED = "profiled";
    public static final String SKIPPED = "skipped";
    public static final String JUDGE_CALLS = "judgeCalls";
    public static final String INPUT_TOKENS = "inputTokens";
    public static final String OUTPUT_TOKENS = "outputTokens";
    public static final String BY_SOURCE = "bySource";
    public static final String CHANGED = "changed";

    private final ProductRepository productRepository;
    private final WearProfileService wearProfileService;
    private final WearProfilePersistenceService persistenceService;
    private final WearProfileMetaCodec metaCodec;
    private final AiModelSelection aiModelSelection;
    private final DecisionModelClient decisionModelClient;
    private final CatalogWearProfileProperties properties;
    private final Clock clock;
    private final ChunkedJobRunner runner;

    @Override
    public String type() {
        return TYPE;
    }

    @Override
    public String labelKey() {
        return "admin.job.wearProfile";
    }

    @Override
    public Set<JobParameter> acceptedParameters() {
        return Set.of(JobParameter.LIMIT, JobParameter.MODE);
    }

    @Override
    public JobAvailability availability() {
        return JobAvailability.providerConfigured(decisionModelClient.configured());
    }

    @Override
    public void validate(JobParameters parameters, Map<String, String> fieldErrors) {
        if (WearProfileMode.parse(parameters.mode()).isEmpty()) {
            fieldErrors.put(JobParameter.MODE.fieldName(), "must be one of NEW, RULES or ALL");
        }
    }

    @Override
    public long total(JobParameters parameters) {
        return parameters.limitOr(productRepository.countWearProfilable(mode(parameters), LocalDateTime.now(clock)));
    }

    @Override
    public void run(JobContext context) {
        WearProfileMode mode = mode(context.parameters());
        Optional<Checkpoint> resumed = context.checkpoint().flatMap(Checkpoint::parse);
        LocalDateTime cutoff = resumed.map(Checkpoint::cutoff).orElseGet(() -> LocalDateTime.now(clock));
        UUID cursor = resumed.map(Checkpoint::after).orElse(ProductEmbeddingColumnRepository.FIRST_ID);
        context.saveCheckpoint(new Checkpoint(cutoff, cursor).format());
        Function<WearProfileSubject, WearProfileOutcome> profiler = profiler(mode);
        ChunkPlan<WearProfileSubject> plan = ChunkPlan.<WearProfileSubject>builder()
                .startAfter(cursor)
                .chunkSize(properties.chunkSize())
                .limitedToRemaining(true)
                .nextChunk((after, size) -> productRepository.findWearProfilableAfter(after, size, mode, cutoff)
                        .stream()
                        .map(product -> WearProfileSubject.of(product, metaCodec.currentValues(product)))
                        .toList())
                .idOf(WearProfileSubject::id)
                .checkpoint(after -> new Checkpoint(cutoff, after).format())
                .build();
        try (ExecutorService pool = Executors.newFixedThreadPool(properties.concurrency(),
                Thread.ofPlatform().name("wear-profile-", 0).daemon(true).factory())) {
            runner.forEachChunk(context, plan,
                    chunk -> context.callLongStep(() -> profileChunk(context, mode, profiler, pool, chunk)));
        }
    }

    static String bySourceKey(WearAttribute attribute, WearSource source) {
        return BY_SOURCE + "." + attribute.key() + "." + source.summaryKey();
    }

    private static WearProfileMode mode(JobParameters parameters) {
        return WearProfileMode.parse(parameters.mode()).orElseThrow(() ->
                new IllegalArgumentException("Unknown wear profile mode " + parameters.mode()));
    }

    private Function<WearProfileSubject, WearProfileOutcome> profiler(WearProfileMode mode) {
        if (!mode.asksTheJudge()) {
            return wearProfileService::reapplyRules;
        }
        String model = aiModelSelection.classifierModel();
        return subject -> wearProfileService.profile(subject, model);
    }

    private ChunkResult profileChunk(JobContext context, WearProfileMode mode,
                                     Function<WearProfileSubject, WearProfileOutcome> profiler, ExecutorService pool,
                                     List<WearProfileSubject> chunk) {
        return runner.eachItemInParallel(context, pool, chunk, profiler,
                (subject, outcome) -> apply(context, mode, subject, outcome),
                subject -> subject.id().toString(),
                (subject, failure) -> log.warn("Wear profiling failed for product {} in job {}: {}", subject.id(),
                        context.jobId(), failure.getMessage()),
                "The wear profiling was interrupted");
    }

    private void apply(JobContext context, WearProfileMode mode, WearProfileSubject subject,
                       WearProfileOutcome outcome) {
        if (outcome.judged()) {
            context.incrementSummary(JUDGE_CALLS, 1);
            context.incrementSummary(INPUT_TOKENS, outcome.inputTokens());
            context.incrementSummary(OUTPUT_TOKENS, outcome.outputTokens());
        }
        if (store(context, mode, subject, outcome)) {
            context.incrementSummary(PROFILED, 1);
            outcome.values().forEach((attribute, value) ->
                    context.incrementSummary(bySourceKey(attribute, value.source()), 1));
        } else {
            context.incrementSummary(SKIPPED, 1);
        }
    }

    private boolean store(JobContext context, WearProfileMode mode, WearProfileSubject subject,
                          WearProfileOutcome outcome) {
        if (mode == WearProfileMode.RULES && outcome.values().equals(subject.current())) {
            return true;
        }
        if (!persistenceService.save(subject, outcome.values())) {
            return false;
        }
        if (mode == WearProfileMode.RULES && outcome.changesValuesOf(subject.current())) {
            context.incrementSummary(CHANGED, 1);
        }
        return true;
    }

    record Checkpoint(LocalDateTime cutoff, UUID after) {

        private static final char SEPARATOR = '|';

        static Optional<Checkpoint> parse(String value) {
            int separator = value.indexOf(SEPARATOR);
            if (separator < 0) {
                return Optional.empty();
            }
            try {
                return Optional.of(new Checkpoint(LocalDateTime.parse(value.substring(0, separator)),
                        UUID.fromString(value.substring(separator + 1))));
            } catch (DateTimeParseException | IllegalArgumentException exception) {
                return Optional.empty();
            }
        }

        String format() {
            return cutoff.toString() + SEPARATOR + after;
        }
    }
}
