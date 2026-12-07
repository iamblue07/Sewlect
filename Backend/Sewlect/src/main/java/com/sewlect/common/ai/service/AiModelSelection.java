package com.sewlect.common.ai.service;

import com.sewlect.common.ai.domain.EmbeddingShadow;
import com.sewlect.common.ai.entity.AiModelSetting;
import com.sewlect.common.ai.enums.AiModelRole;
import com.sewlect.common.ai.properties.AiModelProperties;
import com.sewlect.common.ai.properties.DeepInfraProperties;
import com.sewlect.common.ai.repository.AiModelSettingRepository;
import com.sewlect.common.exception.BadRequestException;
import com.sewlect.common.exception.ConflictException;
import org.jspecify.annotations.Nullable;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.time.Clock;
import java.time.LocalDateTime;
import java.util.EnumMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Service
@EnableConfigurationProperties(AiModelProperties.class)
public class AiModelSelection {

    private static final Set<AiModelRole> SELECTABLE_ROLES = Set.of(AiModelRole.CHAT, AiModelRole.CLASSIFIER);

    private final AiModelSettingRepository repository;
    private final AiModelProperties properties;
    private final DeepInfraProperties deepInfraProperties;
    private final Clock clock;

    private volatile @Nullable Map<AiModelRole, AiModelSetting> settings;

    public AiModelSelection(AiModelSettingRepository repository, AiModelProperties properties,
                            DeepInfraProperties deepInfraProperties, Clock clock) {
        this.repository = repository;
        this.properties = properties;
        this.deepInfraProperties = deepInfraProperties;
        this.clock = clock;
    }

    public String chatModel() {
        return selected(AiModelRole.CHAT).orElse(deepInfraProperties.chatModel());
    }

    public String classifierModel() {
        return selected(AiModelRole.CLASSIFIER).orElse(properties.classifierDefault());
    }

    public String embeddingModel() {
        return selected(AiModelRole.EMBEDDING).orElse(deepInfraProperties.embeddingModel());
    }

    public String guardModel() {
        return deepInfraProperties.guardModel();
    }

    public Optional<EmbeddingShadow> embeddingShadow() {
        return Optional.ofNullable(snapshot().get(AiModelRole.EMBEDDING_SHADOW))
                .map(setting -> new EmbeddingShadow(setting.getModel(), setting.isPreviousActive()));
    }

    public List<String> allowedModels(AiModelRole role) {
        Set<String> allowed = new LinkedHashSet<>();
        switch (role) {
            case CHAT -> {
                allowed.add(deepInfraProperties.chatModel());
                allowed.addAll(properties.chat());
            }
            case CLASSIFIER -> {
                allowed.add(properties.classifierDefault());
                allowed.addAll(properties.classifier());
            }
            case EMBEDDING, EMBEDDING_SHADOW -> {
                allowed.add(deepInfraProperties.embeddingModel());
                allowed.addAll(properties.embedding());
            }
        }
        return List.copyOf(allowed);
    }

    public boolean isAllowed(AiModelRole role, String model) {
        return allowedModels(role).contains(model);
    }

    @Transactional
    public void select(AiModelRole role, String model, UUID adminId) {
        if (!SELECTABLE_ROLES.contains(role)) {
            throw new BadRequestException("Only the CHAT and CLASSIFIER models can be selected directly");
        }
        if (!isAllowed(role, model)) {
            throw new BadRequestException("Model '" + model + "' is not in the " + role + " allow-list");
        }
        save(role, model, false, adminId);
    }

    @Transactional
    public void setEmbeddingShadow(String model, @Nullable UUID adminId) {
        if (!isAllowed(AiModelRole.EMBEDDING, model)) {
            throw new BadRequestException("Model '" + model + "' is not in the EMBEDDING allow-list");
        }
        save(AiModelRole.EMBEDDING_SHADOW, model, false, adminId);
    }

    @Transactional
    public void clearEmbeddingShadow() {
        repository.deleteById(AiModelRole.EMBEDDING_SHADOW);
        refreshAfterCommit();
    }

    @Transactional
    public void swapEmbedding(UUID adminId) {
        AiModelSetting shadow = repository.findById(AiModelRole.EMBEDDING_SHADOW)
                .orElseThrow(() -> new ConflictException("There is no shadow embedding model to swap in"));
        String previouslyActive = embeddingModel();
        save(AiModelRole.EMBEDDING, shadow.getModel(), false, adminId);
        save(AiModelRole.EMBEDDING_SHADOW, previouslyActive, true, adminId);
    }

    public void refresh() {
        Map<AiModelRole, AiModelSetting> loaded = new EnumMap<>(AiModelRole.class);
        repository.findAll().forEach(setting -> loaded.put(setting.getRole(), setting));
        settings = loaded;
    }

    private void save(AiModelRole role, String model, boolean previousActive, @Nullable UUID adminId) {
        AiModelSetting setting = repository.findById(role)
                .orElseGet(() -> AiModelSetting.builder().role(role).build());
        setting.setModel(model);
        setting.setPreviousActive(previousActive);
        setting.setUpdatedBy(adminId);
        setting.setUpdatedAt(LocalDateTime.now(clock));
        repository.save(setting);
        refreshAfterCommit();
    }

    private void refreshAfterCommit() {
        if (!TransactionSynchronizationManager.isSynchronizationActive()) {
            refresh();
            return;
        }
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                refresh();
            }
        });
    }

    private Optional<String> selected(AiModelRole role) {
        return Optional.ofNullable(snapshot().get(role)).map(AiModelSetting::getModel);
    }

    private Map<AiModelRole, AiModelSetting> snapshot() {
        Map<AiModelRole, AiModelSetting> current = settings;
        if (current == null) {
            refresh();
            current = settings;
        }
        return current;
    }
}
