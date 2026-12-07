package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.domain.EmbeddingChunkResult;
import com.sewlect.catalog.domain.ProductDescription;
import com.sewlect.catalog.enums.EmbeddingTarget;
import com.sewlect.catalog.repository.ProductEmbeddingColumnRepository;
import com.sewlect.catalog.service.CatalogEmbeddingService;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.job.domain.JobAvailability;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Set;
import java.util.UUID;

@Component
@AllArgsConstructor
public class EmbedMissingJobHandler implements JobHandler {

    public static final String TYPE = "EMBED_MISSING";

    private final CatalogEmbeddingService catalogEmbeddingService;
    private final ProductEmbeddingColumnRepository embeddingColumnRepository;
    private final AiModelSelection aiModelSelection;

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
        return "admin.job.embedMissing";
    }

    @Override
    public Set<JobParameter> acceptedParameters() {
        return Set.of(JobParameter.LIMIT);
    }

    @Override
    public JobAvailability availability() {
        return JobAvailability.providerConfigured(catalogEmbeddingService.providerConfigured());
    }

    @Override
    public long total(JobParameters parameters) {
        return parameters.limitOr(embeddingColumnRepository.countMissing(EmbeddingTarget.LIVE));
    }

    @Override
    public void run(JobContext context) {
        String model = aiModelSelection.embeddingModel();
        UUID cursor = ProductEmbeddingColumnRepository.FIRST_ID;
        while (context.remaining() > 0 && !context.cancelRequested()) {
            int size = (int) Math.min(catalogEmbeddingService.chunkSize(), context.remaining());
            List<ProductDescription> chunk = embeddingColumnRepository.findMissingAfter(EmbeddingTarget.LIVE, cursor, size);
            if (chunk.isEmpty()) {
                return;
            }
            EmbeddingChunkResult result = context.callLongStep(
                    () -> catalogEmbeddingService.embedDescriptions(chunk, model, EmbeddingTarget.LIVE));
            result.failures().forEach((productId, message) -> context.recordItemError(productId.toString(), message));
            cursor = chunk.getLast().id();
            context.reportProgress(result.succeeded(), result.failures().size());
        }
    }
}
