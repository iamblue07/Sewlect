package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.domain.EmbeddingChunkResult;
import com.sewlect.catalog.domain.ProductDescription;
import com.sewlect.catalog.enums.EmbeddingTarget;
import com.sewlect.catalog.repository.ProductEmbeddingColumnRepository;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.service.CatalogEmbeddingService;
import com.sewlect.common.ai.domain.EmbeddingShadow;
import com.sewlect.common.ai.enums.AiModelRole;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.job.domain.JobAvailability;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import com.sewlect.common.persistence.support.ConnectionPoolRefresher;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Slf4j
@Component
@AllArgsConstructor
public class ReembedAllJobHandler implements JobHandler {

    // The job type is stored with every job and sent by the admin app, so it is part of the contract.
    public static final String TYPE = "REEMBED_ALL";

    private final CatalogEmbeddingService catalogEmbeddingService;
    private final ProductEmbeddingColumnRepository embeddingColumnRepository;
    private final ProductRepository productRepository;
    private final AiModelSelection aiModelSelection;
    private final ConnectionPoolRefresher connectionPoolRefresher;

    @Override
    public String type() {
        return TYPE;
    }

    @Override
    public String conflictGroup() {
        return CatalogEmbeddingService.EMBEDDINGS_JOB_GROUP;
    }

    @Override
    public String labelKey() {
        return "admin.job.reembedAll";
    }

    @Override
    public Set<JobParameter> acceptedParameters() {
        return Set.of(JobParameter.MODEL);
    }

    @Override
    public JobAvailability availability() {
        return JobAvailability.providerConfigured(catalogEmbeddingService.providerConfigured());
    }

    @Override
    public void validate(JobParameters parameters, Map<String, String> fieldErrors) {
        if (parameters.model() != null && !aiModelSelection.isAllowed(AiModelRole.EMBEDDING, parameters.model())) {
            fieldErrors.put(JobParameter.MODEL.fieldName(), "is not in the embedding allow-list");
        }
    }

    @Override
    public long total(JobParameters parameters) {
        String model = modelOf(parameters);
        if (targetOf(model) == EmbeddingTarget.LIVE) {
            return productRepository.countByDescriptionIsNotNull();
        }
        return shadowHolds(model)
                ? embeddingColumnRepository.countMissing(EmbeddingTarget.SHADOW)
                : productRepository.countByDescriptionIsNotNull();
    }

    @Override
    public void run(JobContext context) {
        String model = modelOf(context.parameters());
        if (targetOf(model) == EmbeddingTarget.LIVE) {
            rewriteLive(context, model);
            return;
        }
        prepareShadow(model, context);
        fillShadow(context, model);
        if (!context.cancelRequested()) {
            log.info("Job {} is building the shadow embedding index", context.jobId());
            context.runLongStep(embeddingColumnRepository::buildShadowIndex);
        }
    }

    private void rewriteLive(JobContext context, String model) {
        UUID cursor = context.checkpoint().map(UUID::fromString).orElse(ProductEmbeddingColumnRepository.FIRST_ID);
        while (!context.cancelRequested()) {
            List<ProductDescription> chunk = embeddingColumnRepository.findDescribedAfter(
                    cursor, catalogEmbeddingService.chunkSize());
            if (chunk.isEmpty()) {
                return;
            }
            cursor = chunk.getLast().id();
            context.saveCheckpoint(cursor.toString());
            record(context, context.callLongStep(
                    () -> catalogEmbeddingService.embedDescriptions(chunk, model, EmbeddingTarget.LIVE)));
        }
    }

    private void prepareShadow(String model, JobContext context) {
        if (shadowHolds(model)) {
            return;
        }
        log.info("Job {} is clearing the shadow embedding column for {}", context.jobId(), model);
        embeddingColumnRepository.resetShadow();
        connectionPoolRefresher.refresh();
        aiModelSelection.setEmbeddingShadow(model, context.startedBy());
    }

    private void fillShadow(JobContext context, String model) {
        UUID cursor = ProductEmbeddingColumnRepository.FIRST_ID;
        while (!context.cancelRequested()) {
            List<ProductDescription> chunk = embeddingColumnRepository.findMissingAfter(
                    EmbeddingTarget.SHADOW, cursor, catalogEmbeddingService.chunkSize());
            if (chunk.isEmpty()) {
                return;
            }
            cursor = chunk.getLast().id();
            record(context, context.callLongStep(
                    () -> catalogEmbeddingService.embedDescriptions(chunk, model, EmbeddingTarget.SHADOW)));
        }
    }

    private static void record(JobContext context, EmbeddingChunkResult result) {
        result.failures().forEach((productId, message) -> context.recordItemError(productId.toString(), message));
        context.reportProgress(result.succeeded(), result.failures().size());
    }

    private boolean shadowHolds(String model) {
        return aiModelSelection.embeddingShadow().map(EmbeddingShadow::model).filter(model::equals).isPresent();
    }

    private String modelOf(JobParameters parameters) {
        return parameters.model() != null ? parameters.model() : aiModelSelection.embeddingModel();
    }

    private EmbeddingTarget targetOf(String model) {
        return model.equals(aiModelSelection.embeddingModel()) ? EmbeddingTarget.LIVE : EmbeddingTarget.SHADOW;
    }
}
