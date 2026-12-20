package com.sewlect.admin.service;

import com.sewlect.admin.dto.AdminModelsResponse;
import com.sewlect.admin.dto.ModelRoleResponse;
import com.sewlect.admin.support.AdminResponseMapper;
import com.sewlect.catalog.domain.EmbeddingShadowStatus;
import com.sewlect.catalog.service.EmbeddingSwapService;
import com.sewlect.common.ai.enums.AiModelRole;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.logging.support.SecurityEventLogger;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InOrder;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.assertj.core.api.Assertions.tuple;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.inOrder;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;

@ExtendWith(MockitoExtension.class)
class AdminModelServiceTest {

    @Mock
    private AiModelSelection aiModelSelection;

    @Mock
    private EmbeddingSwapService embeddingSwapService;

    @Mock
    private SecurityEventLogger securityEventLogger;

    private AdminModelService service;
    private UUID adminId;

    @BeforeEach
    void setUp() {
        service = new AdminModelService(aiModelSelection, embeddingSwapService, securityEventLogger,
                new AdminResponseMapper());
        adminId = UUID.randomUUID();
        lenient().when(aiModelSelection.chatModel()).thenReturn("openai/gpt-oss-120b");
        lenient().when(aiModelSelection.classifierModel()).thenReturn("nace-ai/drex-max-v2");
        lenient().when(aiModelSelection.embeddingModel()).thenReturn("Qwen/Qwen3-Embedding-4B");
        lenient().when(aiModelSelection.guardModel()).thenReturn("meta-llama/Llama-Guard-4-12B");
        lenient().when(aiModelSelection.allowedModels(any())).thenReturn(List.of("a", "b"));
        lenient().when(embeddingSwapService.shadowStatus())
                .thenReturn(new EmbeddingShadowStatus("Qwen/Qwen3-Embedding-8B", false, 10, 10, true));
    }

    @Test
    void get_listsEachRoleWithItsAllowListAndOnlyChatAndClassifierSelectable() {
        AdminModelsResponse response = service.get();

        assertThat(response.roles())
                .extracting(ModelRoleResponse::role, ModelRoleResponse::activeModel, ModelRoleResponse::selectable)
                .containsExactly(
                        tuple(AiModelRole.CHAT, "openai/gpt-oss-120b", true),
                        tuple(AiModelRole.CLASSIFIER, "nace-ai/drex-max-v2", true),
                        tuple(AiModelRole.EMBEDDING, "Qwen/Qwen3-Embedding-4B", false));
        assertThat(response.guardModel()).isEqualTo("meta-llama/Llama-Guard-4-12B");
        assertThat(response.shadow().model()).isEqualTo("Qwen/Qwen3-Embedding-8B");
        assertThat(response.shadow().complete()).isTrue();
    }

    @Test
    void select_changesTheModelThenLogsTheEvent() {
        service.select(AiModelRole.CHAT, "openai/gpt-oss-20b", adminId);

        InOrder order = inOrder(aiModelSelection, securityEventLogger);
        order.verify(aiModelSelection).select(AiModelRole.CHAT, "openai/gpt-oss-20b", adminId);
        order.verify(securityEventLogger).aiModelChanged(adminId, "CHAT", "openai/gpt-oss-20b");
    }

    @Test
    void select_rejectedModel_logsNothing() {
        doThrow(new IllegalArgumentException("not allowed"))
                .when(aiModelSelection).select(AiModelRole.CHAT, "evil/model", adminId);

        assertThatThrownBy(() -> service.select(AiModelRole.CHAT, "evil/model", adminId))
                .isInstanceOf(IllegalArgumentException.class);
        verify(securityEventLogger, never()).aiModelChanged(any(), anyString(), anyString());
    }

    @Test
    void embeddingActions_delegateToTheSwapService() {
        service.activateEmbedding(adminId);
        service.rollbackEmbedding(adminId);
        service.discardShadow(adminId);

        verify(embeddingSwapService).activate(adminId);
        verify(embeddingSwapService).rollback(adminId);
        verify(embeddingSwapService).discard(adminId);
    }
}
