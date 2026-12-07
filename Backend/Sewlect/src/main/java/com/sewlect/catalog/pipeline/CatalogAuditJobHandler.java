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
import com.sewlect.common.exception.ProviderAccountException;
import com.sewlect.common.job.domain.JobAvailability;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;

@Slf4j
@Component
@AllArgsConstructor
public class CatalogAuditJobHandler implements JobHandler {

    public static final String TYPE = "CATALOG_AUDIT";
    public static final String CONFLICT_GROUP = "CATALOG_AUDIT";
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
        UUID cursor = ProductEmbeddingColumnRepository.FIRST_ID;
        try (ExecutorService pool = Executors.newFixedThreadPool(properties.concurrency(),
                Thread.ofPlatform().name("catalog-audit-", 0).daemon(true).factory())) {
            while (context.remaining() > 0 && !context.cancelRequested()) {
                int size = (int) Math.min(properties.chunkSize(), context.remaining());
                List<AuditedProduct> chunk = productRepository.findAuditableAfter(cursor, size, reaudit, context.jobId()).stream()
                        .map(AuditedProduct::of)
                        .toList();
                if (chunk.isEmpty()) {
                    return;
                }
                context.runLongStep(() -> auditChunk(context, settings, pool, chunk));
                cursor = chunk.getLast().id();
            }
        }
    }

    private void auditChunk(JobContext context, AuditRunSettings settings, ExecutorService pool,
                            List<AuditedProduct> chunk) {
        List<Future<AuditOutcome>> futures = new ArrayList<>(chunk.size());
        for (AuditedProduct product : chunk) {
            futures.add(pool.submit(() -> catalogAuditService.audit(product, settings)));
        }
        long succeeded = 0;
        long failed = 0;
        for (int index = 0; index < chunk.size(); index++) {
            AuditedProduct product = chunk.get(index);
            try {
                AuditOutcome outcome = futures.get(index).get();
                persistenceService.record(context.jobId(), product.id(), settings, outcome);
                context.incrementSummary(outcome.verdict().name(), 1);
                context.incrementSummary(INPUT_TOKENS, outcome.inputTokens());
                context.incrementSummary(OUTPUT_TOKENS, outcome.outputTokens());
                succeeded++;
            } catch (InterruptedException exception) {
                Thread.currentThread().interrupt();
                cancelFrom(futures, index);
                throw new IllegalStateException("The audit was interrupted", exception);
            } catch (ExecutionException | RuntimeException exception) {
                Throwable cause = exception instanceof ExecutionException && exception.getCause() != null
                        ? exception.getCause()
                        : exception;
                if (cause instanceof ProviderAccountException refusal) {
                    cancelFrom(futures, index + 1);
                    context.reportProgress(succeeded, failed);
                    throw refusal;
                }
                log.warn("Catalog audit failed for product {} in job {}: {}", product.id(), context.jobId(),
                        cause.getMessage());
                context.recordItemError(product.id().toString(), String.valueOf(cause.getMessage()));
                failed++;
            }
        }
        context.reportProgress(succeeded, failed);
    }

    private void cancelFrom(List<Future<AuditOutcome>> futures, int fromIndex) {
        futures.subList(fromIndex, futures.size()).forEach(future -> future.cancel(true));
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
