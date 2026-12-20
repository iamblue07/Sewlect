package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.domain.ProductPinRepair;
import com.sewlect.catalog.enums.OpenRowPinRepair;
import com.sewlect.catalog.properties.CatalogPinRepairProperties;
import com.sewlect.catalog.repository.ProductEmbeddingColumnRepository;
import com.sewlect.catalog.service.AuditPinRepairService;
import com.sewlect.common.job.domain.ChunkPlan;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import com.sewlect.common.job.support.ChunkedJobRunner;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.function.BiFunction;
import java.util.function.Consumer;
import java.util.function.Function;

@Slf4j
@Component
@AllArgsConstructor
@EnableConfigurationProperties(CatalogPinRepairProperties.class)
public class AuditPinRepairJobHandler implements JobHandler {

    // The job type is stored with every job and sent by the admin app, so it is part of the contract.
    public static final String TYPE = "AUDIT_PIN_REPAIR";
    // Summary keys are part of the job API: stored results and the admin app read them by name.
    public static final String PRODUCTS_RESTORED = "productsRestored";
    public static final String APPLIED_ROWS_TRIMMED = "appliedRowsTrimmed";
    public static final String APPLIED_ROWS_DISMISSED = "appliedRowsDismissed";
    public static final String OPEN_ROWS_TRIMMED = "openRowsTrimmed";
    public static final String OPEN_ROWS_DISMISSED = "openRowsDismissed";

    private final AuditPinRepairService repairService;
    private final CatalogPinRepairProperties properties;
    private final ChunkedJobRunner runner;

    @Override
    public String type() {
        return TYPE;
    }

    @Override
    public String conflictGroup() {
        return CatalogAuditJobHandler.CONFLICT_GROUP;
    }

    @Override
    public String labelKey() {
        return "admin.job.auditPinRepair";
    }

    @Override
    public Set<JobParameter> acceptedParameters() {
        return Set.of(JobParameter.DRY_RUN);
    }

    @Override
    public long total(JobParameters parameters) {
        return repairService.countProductsToRestore() + repairService.countOpenRowsToTrim();
    }

    @Override
    public void run(JobContext context) {
        boolean dryRun = context.parameters().dryRunRequested();
        Optional<Checkpoint> resumed = context.checkpoint().flatMap(Checkpoint::parse);
        Phase startPhase = resumed.map(Checkpoint::phase).orElse(Phase.PRODUCTS);
        UUID startAfter = resumed.map(Checkpoint::after).orElse(ProductEmbeddingColumnRepository.FIRST_ID);

        if (startPhase == Phase.PRODUCTS) {
            runPhase(context, Phase.PRODUCTS, startAfter, repairService::findProductsToRestore,
                    productId -> repairProduct(context, productId, dryRun));
            startAfter = ProductEmbeddingColumnRepository.FIRST_ID;
        }
        if (!context.cancelRequested()) {
            runPhase(context, Phase.OPEN_ROWS, startAfter, repairService::findOpenRowsToTrim,
                    auditId -> repairOpenRow(context, auditId, dryRun));
        }
    }

    private void runPhase(JobContext context, Phase phase, UUID startAfter,
                          BiFunction<UUID, Integer, List<UUID>> nextChunk, Consumer<UUID> repair) {
        ChunkPlan<UUID> plan = ChunkPlan.<UUID>builder()
                .startAfter(startAfter)
                .chunkSize(properties.chunkSize())
                .nextChunk(nextChunk)
                .idOf(Function.identity())
                .checkpoint(cursor -> new Checkpoint(phase, cursor).format())
                .build();
        runner.forEachChunk(context, plan, chunk -> runner.eachItem(context, chunk, UUID::toString, repair,
                (id, failure) -> log.warn("Pin repair failed for {} {} in job {}: {}", phase, id, context.jobId(),
                        failure.getMessage())));
    }

    private void repairProduct(JobContext context, UUID productId, boolean dryRun) {
        ProductPinRepair repair = repairService.repairProduct(productId, dryRun, context.startedBy());
        if (repair.restored()) {
            context.incrementSummary(PRODUCTS_RESTORED, 1);
        }
        if (repair.appliedRowsTrimmed() > 0) {
            context.incrementSummary(APPLIED_ROWS_TRIMMED, repair.appliedRowsTrimmed());
        }
        if (repair.appliedRowsDismissed() > 0) {
            context.incrementSummary(APPLIED_ROWS_DISMISSED, repair.appliedRowsDismissed());
        }
    }

    private void repairOpenRow(JobContext context, UUID auditId, boolean dryRun) {
        OpenRowPinRepair repair = repairService.repairOpenRow(auditId, dryRun, context.startedBy());
        switch (repair) {
            case TRIMMED -> context.incrementSummary(OPEN_ROWS_TRIMMED, 1);
            case DISMISSED -> context.incrementSummary(OPEN_ROWS_DISMISSED, 1);
            case UNCHANGED -> {
            }
        }
    }

    enum Phase {
        PRODUCTS,
        OPEN_ROWS
    }

    record Checkpoint(Phase phase, UUID after) {

        private static final char SEPARATOR = ':';

        static Optional<Checkpoint> parse(String value) {
            int separator = value.indexOf(SEPARATOR);
            if (separator < 0) {
                return Optional.empty();
            }
            try {
                return Optional.of(new Checkpoint(Phase.valueOf(value.substring(0, separator)),
                        UUID.fromString(value.substring(separator + 1))));
            } catch (IllegalArgumentException exception) {
                return Optional.empty();
            }
        }

        String format() {
            return phase.name() + SEPARATOR + after;
        }
    }
}
