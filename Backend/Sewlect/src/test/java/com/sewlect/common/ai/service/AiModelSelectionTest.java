package com.sewlect.common.ai.service;

import com.sewlect.common.ai.domain.EmbeddingShadow;
import com.sewlect.common.ai.entity.AiModelSetting;
import com.sewlect.common.ai.enums.AiModelRole;
import com.sewlect.common.ai.properties.AiModelProperties;
import com.sewlect.common.ai.properties.DeepInfraProperties;
import com.sewlect.common.ai.repository.AiModelSettingRepository;
import com.sewlect.common.exception.BadRequestException;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.Clock;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doAnswer;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AiModelSelectionTest {

    private static final String CHAT_DEFAULT = "openai/gpt-oss-120b";
    private static final String EMBEDDING_DEFAULT = "Qwen/Qwen3-Embedding-4B";

    @Mock
    private AiModelSettingRepository repository;

    private final List<AiModelSetting> stored = new ArrayList<>();
    private final UUID adminId = UUID.randomUUID();
    private AiModelSelection selection;

    @BeforeEach
    void setUp() {
        DeepInfraProperties deepInfra = new DeepInfraProperties("https://api.deepinfra.test/v1/openai", "key",
                EMBEDDING_DEFAULT, CHAT_DEFAULT, "meta-llama/Llama-Guard-4-12B", "low",
                Duration.ofSeconds(60), Duration.ofSeconds(10), 1);
        AiModelProperties properties = new AiModelProperties(List.of(CHAT_DEFAULT, "openai/gpt-oss-20b"),
                List.of("typesafe/jev-1.14.0", "typesafe/jev"), "typesafe/jev-1.14.0",
                List.of(EMBEDDING_DEFAULT, "Qwen/Qwen3-Embedding-8B"));
        selection = new AiModelSelection(repository, properties, deepInfra, Clock.systemUTC());
        lenient().when(repository.findAll()).thenAnswer(invocation -> List.copyOf(stored));
        lenient().when(repository.findById(any())).thenAnswer(invocation -> stored.stream()
                .filter(setting -> setting.getRole() == invocation.getArgument(0)).findFirst());
        lenient().when(repository.save(any())).thenAnswer(invocation -> {
            AiModelSetting setting = invocation.getArgument(0);
            stored.removeIf(existing -> existing.getRole() == setting.getRole());
            stored.add(setting);
            return setting;
        });
    }

    @Test
    void withoutRows_theConfiguredDefaultsApply() {
        assertThat(selection.chatModel()).isEqualTo(CHAT_DEFAULT);
        assertThat(selection.classifierModel()).isEqualTo("typesafe/jev-1.14.0");
        assertThat(selection.embeddingModel()).isEqualTo(EMBEDDING_DEFAULT);
        assertThat(selection.guardModel()).isEqualTo("meta-llama/Llama-Guard-4-12B");
        assertThat(selection.embeddingShadow()).isEmpty();
    }

    @Test
    void select_allowedChatModel_isUsedFromThenOn() {
        selection.select(AiModelRole.CHAT, "openai/gpt-oss-20b", adminId);

        assertThat(selection.chatModel()).isEqualTo("openai/gpt-oss-20b");
        ArgumentCaptor<AiModelSetting> saved = ArgumentCaptor.forClass(AiModelSetting.class);
        verify(repository).save(saved.capture());
        assertThat(saved.getValue().getUpdatedBy()).isEqualTo(adminId);
    }

    @Test
    void select_modelOutsideTheAllowList_is400() {
        assertThatThrownBy(() -> selection.select(AiModelRole.CLASSIFIER, "typesafe/jev-9", adminId))
                .isInstanceOf(BadRequestException.class);
        verify(repository, never()).save(any());
    }

    @Test
    void select_embeddingRole_is400() {
        assertThatThrownBy(() -> selection.select(AiModelRole.EMBEDDING, "Qwen/Qwen3-Embedding-8B", adminId))
                .isInstanceOf(BadRequestException.class);
    }

    @Test
    void allowedModels_alwaysIncludeTheConfiguredDefault() {
        assertThat(selection.allowedModels(AiModelRole.EMBEDDING))
                .containsExactly(EMBEDDING_DEFAULT, "Qwen/Qwen3-Embedding-8B");
    }

    @Test
    void swapEmbedding_makesTheShadowLiveAndKeepsThePreviousModelAsTheShadow() {
        selection.setEmbeddingShadow("Qwen/Qwen3-Embedding-8B", adminId);

        selection.swapEmbedding(adminId);

        assertThat(selection.embeddingModel()).isEqualTo("Qwen/Qwen3-Embedding-8B");
        assertThat(selection.embeddingShadow()).contains(new EmbeddingShadow(EMBEDDING_DEFAULT, true));

        selection.swapEmbedding(adminId);

        assertThat(selection.embeddingModel()).isEqualTo(EMBEDDING_DEFAULT);
        assertThat(selection.embeddingShadow()).contains(new EmbeddingShadow("Qwen/Qwen3-Embedding-8B", true));
    }

    @Test
    void clearEmbeddingShadow_removesTheShadowRow() {
        selection.setEmbeddingShadow("Qwen/Qwen3-Embedding-8B", adminId);
        doAnswer(invocation -> {
            stored.removeIf(setting -> setting.getRole() == AiModelRole.EMBEDDING_SHADOW);
            return null;
        }).when(repository).deleteById(AiModelRole.EMBEDDING_SHADOW);

        selection.clearEmbeddingShadow();

        assertThat(selection.embeddingShadow()).isEqualTo(Optional.empty());
    }
}
