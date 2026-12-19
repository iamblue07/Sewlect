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
import com.sewlect.common.exception.ProviderAccountException;
import com.sewlect.common.job.domain.JobAvailability;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.time.LocalDateTime;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.function.Function;

@Slf4j
@Component
@AllArgsConstructor
public class WearProfileJobHandler implements JobHandler {

    public static final String TYPE = "WEAR_PROFILE";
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
        try (ExecutorService pool = Executors.newFixedThreadPool(properties.concurrency(),
                Thread.ofPlatform().name("wear-profile-", 0).daemon(true).factory())) {
            while (context.remaining() > 0 && !context.cancelRequested()) {
                int size = (int) Math.min(properties.chunkSize(), context.remaining());
                List<WearProfileSubject> chunk = productRepository.findWearProfilableAfter(cursor, size, mode, cutoff)
                        .stream()
                        .map(product -> WearProfileSubject.of(product, metaCodec.currentValues(product)))
                        .toList();
                if (chunk.isEmpty()) {
                    return;
                }
                Checkpoint next = new Checkpoint(cutoff, chunk.getLast().id());
                context.runLongStep(() -> profileChunk(context, mode, profiler, pool, chunk, next));
                cursor = next.after();
            }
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

    private void profileChunk(JobContext context, WearProfileMode mode,
                              Function<WearProfileSubject, WearProfileOutcome> profiler, ExecutorService pool,
                              List<WearProfileSubject> chunk, Checkpoint next) {
        List<Future<WearProfileOutcome>> futures = new ArrayList<>(chunk.size());
        for (WearProfileSubject subject : chunk) {
            futures.add(pool.submit(() -> profiler.apply(subject)));
        }
        long succeeded = 0;
        long failed = 0;
        for (int index = 0; index < chunk.size(); index++) {
            WearProfileSubject subject = chunk.get(index);
            try {
                WearProfileOutcome outcome = futures.get(index).get();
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
                succeeded++;
            } catch (InterruptedException exception) {
                Thread.currentThread().interrupt();
                cancelFrom(futures, index);
                throw new IllegalStateException("The wear profiling was interrupted", exception);
            } catch (ExecutionException | RuntimeException exception) {
                Throwable cause = exception instanceof ExecutionException && exception.getCause() != null
                        ? exception.getCause()
                        : exception;
                if (cause instanceof ProviderAccountException refusal) {
                    cancelFrom(futures, index + 1);
                    context.reportProgress(succeeded, failed);
                    throw refusal;
                }
                log.warn("Wear profiling failed for product {} in job {}: {}", subject.id(), context.jobId(),
                        cause.getMessage());
                context.recordItemError(subject.id().toString(), String.valueOf(cause.getMessage()));
                failed++;
            }
        }
        context.saveCheckpoint(next.format());
        context.reportProgress(succeeded, failed);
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

    private void cancelFrom(List<Future<WearProfileOutcome>> futures, int fromIndex) {
        futures.subList(fromIndex, futures.size()).forEach(future -> future.cancel(true));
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
