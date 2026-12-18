package com.sewlect.common.ai.service;

import ch.qos.logback.classic.Level;
import com.sewlect.common.ai.domain.DecisionModelLimits;
import com.sewlect.common.ai.domain.EmbeddingShadow;
import com.sewlect.common.ai.entity.AiModelSetting;
import com.sewlect.common.ai.enums.AiModelRole;
import com.sewlect.common.ai.properties.AiModelProperties;
import com.sewlect.common.ai.properties.DeepInfraProperties;
import com.sewlect.common.ai.repository.AiModelSettingRepository;
import com.sewlect.common.exception.BadRequestException;
import com.sewlect.support.DeepInfraTestProperties;
import com.sewlect.support.LogCapture;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.boot.context.properties.bind.Binder;
import org.springframework.boot.context.properties.bind.PropertySourcesPlaceholdersResolver;
import org.springframework.boot.context.properties.source.ConfigurationPropertySources;
import org.springframework.core.env.MutablePropertySources;
import org.springframework.core.env.PropertiesPropertySource;
import org.springframework.core.io.ClassPathResource;
import org.springframework.core.io.support.PropertiesLoaderUtils;

import java.time.Clock;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.Properties;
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
        DeepInfraProperties deepInfra = DeepInfraTestProperties.of("key", EMBEDDING_DEFAULT, CHAT_DEFAULT);
        AiModelProperties properties = new AiModelProperties(List.of(CHAT_DEFAULT, "openai/gpt-oss-20b"),
                List.of("nace-ai/drex-max-v2"), "nace-ai/drex-max-v2",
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
        assertThat(selection.classifierModel()).isEqualTo("nace-ai/drex-max-v2");
        assertThat(selection.embeddingModel()).isEqualTo(EMBEDDING_DEFAULT);
        assertThat(selection.guardModel()).isEqualTo("meta-llama/Llama-Guard-4-12B");
        assertThat(selection.embeddingShadow()).isEmpty();
    }

    @Test
    void storedChatOrClassifierOutsideTheAllowList_fallsBackToTheDefaultAndWarnsOncePerModel() {
        stored.add(setting(AiModelRole.CLASSIFIER, "Cloudflare/clef"));
        stored.add(setting(AiModelRole.CHAT, "openai/retired-model"));

        try (LogCapture logs = LogCapture.of(AiModelSelection.class)) {
            assertThat(selection.classifierModel()).isEqualTo("nace-ai/drex-max-v2");
            assertThat(selection.classifierModel()).isEqualTo("nace-ai/drex-max-v2");
            assertThat(selection.chatModel()).isEqualTo(CHAT_DEFAULT);
            assertThat(selection.chatModel()).isEqualTo(CHAT_DEFAULT);

            assertThat(logs.messages(Level.WARN)).hasSize(2)
                    .anySatisfy(message -> assertThat(message)
                            .contains("CLASSIFIER", "Cloudflare/clef", "using the configured default"))
                    .anySatisfy(message -> assertThat(message)
                            .contains("CHAT", "openai/retired-model", "using the configured default"));
        }
    }

    @Test
    void aStoredRetiredDrexMaxSelection_fallsBackToDrexMaxV2() {
        stored.add(setting(AiModelRole.CLASSIFIER, "nace-ai/drex-max"));

        assertThat(selection.classifierModel()).isEqualTo("nace-ai/drex-max-v2");
    }

    @Test
    void storedEmbeddingOutsideTheAllowList_isKeptAndWarnsOnce() {
        stored.add(setting(AiModelRole.EMBEDDING, "Qwen/Qwen3-Embedding-0.6B"));

        try (LogCapture logs = LogCapture.of(AiModelSelection.class)) {
            assertThat(selection.embeddingModel()).isEqualTo("Qwen/Qwen3-Embedding-0.6B");
            assertThat(selection.embeddingModel()).isEqualTo("Qwen/Qwen3-Embedding-0.6B");

            assertThat(logs.messages(Level.WARN)).singleElement().satisfies(message -> assertThat(message)
                    .contains("EMBEDDING", "Qwen/Qwen3-Embedding-0.6B", "keeping it, because the live vectors use it"));
        }
    }

    @Test
    void storedEmbeddingInsideTheAllowList_isUsedWithoutWarning() {
        stored.add(setting(AiModelRole.EMBEDDING, "Qwen/Qwen3-Embedding-8B"));

        try (LogCapture logs = LogCapture.of(AiModelSelection.class)) {
            assertThat(selection.embeddingModel()).isEqualTo("Qwen/Qwen3-Embedding-8B");

            assertThat(logs.messages(Level.WARN)).isEmpty();
        }
    }

    @Test
    void storedModelInsideTheAllowList_isUsed() {
        stored.add(setting(AiModelRole.CHAT, "openai/gpt-oss-20b"));
        stored.add(setting(AiModelRole.CLASSIFIER, "nace-ai/drex-max-v2"));

        assertThat(selection.chatModel()).isEqualTo("openai/gpt-oss-20b");
        assertThat(selection.classifierModel()).isEqualTo("nace-ai/drex-max-v2");
    }

    @Test
    void applicationProperties_allowOnlyDrexMaxAsTheJudge() throws Exception {
        Properties file = PropertiesLoaderUtils.loadProperties(new ClassPathResource("application.properties"));
        MutablePropertySources sources = new MutablePropertySources();
        sources.addFirst(new PropertiesPropertySource("application", file));
        Binder binder = new Binder(ConfigurationPropertySources.from(sources),
                new PropertySourcesPlaceholdersResolver(sources));

        AiModelProperties bound = binder.bind("common.ai.models", AiModelProperties.class).get();

        assertThat(bound.classifier()).containsExactly(DecisionModelLimits.DREX_MAX_V2);
        assertThat(bound.classifierDefault()).isEqualTo(DecisionModelLimits.DREX_MAX_V2);
        assertThat(bound.classifier()).doesNotContain("nace-ai/drex-v2.0", "Cloudflare/clef");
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
        assertThatThrownBy(() -> selection.select(AiModelRole.CLASSIFIER, "nace-ai/drex-v2.0", adminId))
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

    private AiModelSetting setting(AiModelRole role, String model) {
        return AiModelSetting.builder().role(role).model(model).build();
    }
}
