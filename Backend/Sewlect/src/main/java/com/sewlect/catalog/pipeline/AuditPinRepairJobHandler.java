package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.domain.ProductPinRepair;
import com.sewlect.catalog.enums.OpenRowPinRepair;
import com.sewlect.catalog.repository.ProductEmbeddingColumnRepository;
import com.sewlect.catalog.service.AuditPinRepairService;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.function.BiFunction;

@Slf4j
@Component
@AllArgsConstructor
public class AuditPinRepairJobHandler implements JobHandler {

    public static final String TYPE = "AUDIT_PIN_REPAIR";
    public static final String PRODUCTS_RESTORED = "productsRestored";
    public static final String APPLIED_ROWS_TRIMMED = "appliedRowsTrimmed";
    public static final String APPLIED_ROWS_DISMISSED = "appliedRowsDismissed";
    public static final String OPEN_ROWS_TRIMMED = "openRowsTrimmed";
    public static final String OPEN_ROWS_DISMISSED = "openRowsDismissed";
    static final int CHUNK_SIZE = 50;

    private final AuditPinRepairService repairService;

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
                          BiFunction<UUID, Integer, List<UUID>> nextChunk, ItemRepair repair) {
        UUID cursor = startAfter;
        while (!context.cancelRequested()) {
            List<UUID> chunk = nextChunk.apply(cursor, CHUNK_SIZE);
            if (chunk.isEmpty()) {
                return;
            }
            long succeeded = 0;
            long failed = 0;
            for (UUID id : chunk) {
                try {
                    repair.repair(id);
                    succeeded++;
                } catch (RuntimeException exception) {
                    log.warn("Pin repair failed for {} {} in job {}: {}", phase, id, context.jobId(),
                            exception.getMessage());
                    context.recordItemError(id.toString(), String.valueOf(exception.getMessage()));
                    failed++;
                }
                cursor = id;
            }
            context.saveCheckpoint(new Checkpoint(phase, cursor).format());
            context.reportProgress(succeeded, failed);
        }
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

    @FunctionalInterface
    private interface ItemRepair {
        void repair(UUID id);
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
