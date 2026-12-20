package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.domain.EmbeddingChunkResult;
import com.sewlect.catalog.domain.ProductDescription;
import com.sewlect.catalog.enums.EmbeddingTarget;
import com.sewlect.catalog.repository.ProductEmbeddingColumnRepository;
import com.sewlect.catalog.service.CatalogEmbeddingService;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.job.domain.ChunkPlan;
import com.sewlect.common.job.domain.ChunkResult;
import com.sewlect.common.job.domain.JobAvailability;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;
import com.sewlect.common.job.support.ChunkedJobRunner;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.Set;

@Component
@AllArgsConstructor
public class EmbedMissingJobHandler implements JobHandler {

    // The job type is stored with every job and sent by the admin app, so it is part of the contract.
    public static final String TYPE = "EMBED_MISSING";

    private final CatalogEmbeddingService catalogEmbeddingService;
    private final ProductEmbeddingColumnRepository embeddingColumnRepository;
    private final AiModelSelection aiModelSelection;
    private final ChunkedJobRunner runner;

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
        ChunkPlan<ProductDescription> plan = ChunkPlan.<ProductDescription>builder()
                .startAfter(ProductEmbeddingColumnRepository.FIRST_ID)
                .chunkSize(catalogEmbeddingService.chunkSize())
                .limitedToRemaining(true)
                .nextChunk((cursor, size) ->
                        embeddingColumnRepository.findMissingAfter(EmbeddingTarget.LIVE, cursor, size))
                .idOf(ProductDescription::id)
                .build();
        runner.forEachChunk(context, plan, chunk -> {
            EmbeddingChunkResult result = context.callLongStep(
                    () -> catalogEmbeddingService.embedDescriptions(chunk, model, EmbeddingTarget.LIVE));
            result.failures().forEach((productId, message) -> context.recordItemError(productId.toString(), message));
            return new ChunkResult(result.succeeded(), result.failures().size());
        });
    }
}
