package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.EmbeddingShadowStatus;
import com.sewlect.catalog.enums.EmbeddingTarget;
import com.sewlect.catalog.repository.ProductEmbeddingColumnRepository;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.common.ai.domain.EmbeddingShadow;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.exception.ConflictException;
import com.sewlect.common.job.service.AdminJobService;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.common.persistence.support.ConnectionPoolRefresher;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.util.Optional;
import java.util.UUID;

@Service
@AllArgsConstructor
public class EmbeddingSwapService {

    private final ProductEmbeddingColumnRepository embeddingColumnRepository;
    private final ProductRepository productRepository;
    private final AiModelSelection aiModelSelection;
    private final AdminJobService adminJobService;
    private final ConnectionPoolRefresher connectionPoolRefresher;
    private final SecurityEventLogger securityEventLogger;

    @Transactional(readOnly = true)
    public EmbeddingShadowStatus shadowStatus() {
        Optional<EmbeddingShadow> shadow = aiModelSelection.embeddingShadow();
        long total = productRepository.countByDescriptionIsNotNull();
        if (shadow.isEmpty()) {
            return new EmbeddingShadowStatus(null, false, 0, total, false);
        }
        return new EmbeddingShadowStatus(shadow.get().model(), shadow.get().previousActive(),
                embeddingColumnRepository.countFilled(EmbeddingTarget.SHADOW), total,
                embeddingColumnRepository.isShadowIndexReady());
    }

    @Transactional
    public String activate(UUID adminId) {
        String model = swap(adminId, false);
        securityEventLogger.embeddingModelActivated(adminId, model);
        return model;
    }

    @Transactional
    public String rollback(UUID adminId) {
        String model = swap(adminId, true);
        securityEventLogger.embeddingModelRolledBack(adminId, model);
        return model;
    }

    @Transactional
    public void discard(UUID adminId) {
        requireNoEmbeddingJob();
        embeddingColumnRepository.resetShadow();
        aiModelSelection.clearEmbeddingShadow();
        refreshPoolAfterCommit();
        securityEventLogger.embeddingShadowDiscarded(adminId);
    }

    private String swap(UUID adminId, boolean rollback) {
        requireNoEmbeddingJob();
        EmbeddingShadow shadow = aiModelSelection.embeddingShadow()
                .orElseThrow(() -> new ConflictException("There is no shadow embedding model"));
        if (shadow.previousActive() != rollback) {
            throw new ConflictException(rollback
                    ? "The shadow does not hold the previously active model; use activate"
                    : "The shadow holds the previously active model; use rollback");
        }
        long missing = embeddingColumnRepository.countMissing(EmbeddingTarget.SHADOW);
        if (missing > 0) {
            throw new ConflictException("The shadow is incomplete: " + missing + " described products have no vector");
        }
        if (!embeddingColumnRepository.isShadowIndexReady()) {
            throw new ConflictException("The shadow index is not built yet");
        }
        embeddingColumnRepository.swapLiveAndShadow();
        aiModelSelection.swapEmbedding(adminId);
        refreshPoolAfterCommit();
        return shadow.model();
    }

    private void requireNoEmbeddingJob() {
        adminJobService.findActive(CatalogEmbeddingService.EMBEDDINGS_JOB_GROUP).ifPresent(job -> {
            throw new ConflictException("A " + job.type() + " job (" + job.id() + ") is writing embeddings");
        });
    }

    private void refreshPoolAfterCommit() {
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                connectionPoolRefresher.refresh();
            }
        });
    }
}
