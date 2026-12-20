package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.domain.AuditOutcome;
import com.sewlect.catalog.domain.AuditRunSettings;
import com.sewlect.catalog.domain.AuditedProduct;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.properties.CatalogAuditProperties;
import com.sewlect.catalog.repository.ProductEmbeddingColumnRepository;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.service.CatalogAuditPersistenceService;
import com.sewlect.catalog.service.CatalogAuditService;
import com.sewlect.catalog.service.CatalogVocabularyQueryService;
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

import java.util.Arrays;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

@Slf4j
@Component
@AllArgsConstructor
public class CatalogAuditJobHandler implements JobHandler {

    // The job type is stored with every job and sent by the admin app, so it is part of the contract.
    public static final String TYPE = "CATALOG_AUDIT";
    public static final String CONFLICT_GROUP = "CATALOG_AUDIT";
    // Summary keys are part of the job API: stored results and the admin app read them by name.
    public static final String INPUT_TOKENS = "inputTokens";
    public static final String OUTPUT_TOKENS = "outputTokens";
    private static final UUID NO_JOB = new UUID(0, 0);

    private final ProductRepository productRepository;
    private final CatalogAuditService catalogAuditService;
    private final CatalogAuditPersistenceService persistenceService;
    private final CatalogVocabularyQueryService vocabularyQueryService;
    private final AiModelSelection aiModelSelection;
    private final DecisionModelClient decisionModelClient;
    private final CatalogAuditProperties properties;
    private final ChunkedJobRunner runner;

    @Override
    public String type() {
        return TYPE;
    }

    @Override
    public String conflictGroup() {
        return CONFLICT_GROUP;
    }

    @Override
    public String labelKey() {
        return "admin.job.catalogAudit";
    }

    @Override
    public Set<JobParameter> acceptedParameters() {
        return Set.of(JobParameter.LIMIT, JobParameter.THRESHOLDS, JobParameter.REAUDIT);
    }

    @Override
    public JobAvailability availability() {
        return JobAvailability.providerConfigured(decisionModelClient.configured());
    }

    @Override
    public void validate(JobParameters parameters, Map<String, String> fieldErrors) {
        Map<String, Double> thresholds = parameters.thresholds();
        if (thresholds == null) {
            return;
        }
        thresholds.forEach((key, value) -> {
            String field = JobParameter.THRESHOLDS.fieldName() + "." + key;
            if (AuditCheck.fromName(key).isEmpty()) {
                fieldErrors.put(field, "is not an audit check; use one of " + Arrays.toString(AuditCheck.values()));
            } else if (value == null || value < 0 || value > 1) {
                fieldErrors.put(field, "must be between 0 and 1");
            }
        });
    }

    @Override
    public long total(JobParameters parameters) {
        return parameters.limitOr(productRepository.countAuditable(parameters.reauditRequested(), NO_JOB));
    }

    @Override
    public void run(JobContext context) {
        AuditRunSettings settings = new AuditRunSettings(aiModelSelection.classifierModel(),
                thresholds(context.parameters()), vocabularyQueryService.allFrequencies());
        boolean reaudit = context.parameters().reauditRequested();
        ChunkPlan<AuditedProduct> plan = ChunkPlan.<AuditedProduct>builder()
                .startAfter(ProductEmbeddingColumnRepository.FIRST_ID)
                .chunkSize(properties.chunkSize())
                .limitedToRemaining(true)
                .nextChunk((cursor, size) -> productRepository
                        .findAuditableAfter(cursor, size, reaudit, context.jobId()).stream()
                        .map(AuditedProduct::of)
                        .toList())
                .idOf(AuditedProduct::id)
                .build();
        try (ExecutorService pool = Executors.newFixedThreadPool(properties.concurrency(),
                Thread.ofPlatform().name("catalog-audit-", 0).daemon(true).factory())) {
            runner.forEachChunk(context, plan,
                    chunk -> context.callLongStep(() -> auditChunk(context, settings, pool, chunk)));
        }
    }

    private ChunkResult auditChunk(JobContext context, AuditRunSettings settings, ExecutorService pool,
                                   List<AuditedProduct> chunk) {
        return runner.eachItemInParallel(context, pool, chunk,
                product -> catalogAuditService.audit(product, settings),
                (product, outcome) -> record(context, settings, product, outcome),
                product -> product.id().toString(),
                (product, failure) -> log.warn("Catalog audit failed for product {} in job {}: {}", product.id(),
                        context.jobId(), failure.getMessage()),
                "The audit was interrupted");
    }

    private void record(JobContext context, AuditRunSettings settings, AuditedProduct product, AuditOutcome outcome) {
        persistenceService.record(context.jobId(), product.id(), settings, outcome);
        context.incrementSummary(outcome.verdict().name(), 1);
        context.incrementSummary(INPUT_TOKENS, outcome.inputTokens());
        context.incrementSummary(OUTPUT_TOKENS, outcome.outputTokens());
    }

    private Map<AuditCheck, Double> thresholds(JobParameters parameters) {
        Map<AuditCheck, Double> thresholds = new EnumMap<>(AuditCheck.class);
        Map<String, Double> requested = parameters.thresholds();
        if (requested != null) {
            requested.forEach((key, value) -> AuditCheck.fromName(key)
                    .filter(check -> value != null)
                    .ifPresent(check -> thresholds.put(check, value)));
        }
        return thresholds;
    }
}
