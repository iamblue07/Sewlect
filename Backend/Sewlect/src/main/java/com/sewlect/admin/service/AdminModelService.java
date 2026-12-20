package com.sewlect.admin.service;

import com.sewlect.admin.dto.AdminModelsResponse;
import com.sewlect.admin.dto.ModelRoleResponse;
import com.sewlect.admin.support.AdminResponseMapper;
import com.sewlect.catalog.service.EmbeddingSwapService;
import com.sewlect.common.ai.enums.AiModelRole;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.logging.support.SecurityEventLogger;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.UUID;

@Service
@AllArgsConstructor
public class AdminModelService {

    private final AiModelSelection aiModelSelection;
    private final EmbeddingSwapService embeddingSwapService;
    private final SecurityEventLogger securityEventLogger;
    private final AdminResponseMapper responseMapper;

    public AdminModelsResponse get() {
        List<ModelRoleResponse> roles = List.of(
                role(AiModelRole.CHAT, aiModelSelection.chatModel(), true),
                role(AiModelRole.CLASSIFIER, aiModelSelection.classifierModel(), true),
                role(AiModelRole.EMBEDDING, aiModelSelection.embeddingModel(), false));
        return new AdminModelsResponse(roles, aiModelSelection.guardModel(),
                responseMapper.toShadow(embeddingSwapService.shadowStatus()));
    }

    public AdminModelsResponse select(AiModelRole role, String model, UUID adminId) {
        aiModelSelection.select(role, model, adminId);
        securityEventLogger.aiModelChanged(adminId, role.name(), model);
        return get();
    }

    public AdminModelsResponse activateEmbedding(UUID adminId) {
        embeddingSwapService.activate(adminId);
        return get();
    }

    public AdminModelsResponse rollbackEmbedding(UUID adminId) {
        embeddingSwapService.rollback(adminId);
        return get();
    }

    public AdminModelsResponse discardShadow(UUID adminId) {
        embeddingSwapService.discard(adminId);
        return get();
    }

    private ModelRoleResponse role(AiModelRole role, String activeModel, boolean selectable) {
        return new ModelRoleResponse(role, activeModel, selectable, aiModelSelection.allowedModels(role));
    }

}
