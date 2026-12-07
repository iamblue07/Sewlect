package com.sewlect.common.ai.entity;

import com.sewlect.common.ai.enums.AiModelRole;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table(name = "ai_model_settings")
public class AiModelSetting {

    @Id
    @Enumerated(EnumType.STRING)
    private AiModelRole role;

    @Column(nullable = false)
    private String model;

    @Column(nullable = false)
    private boolean previousActive;

    private UUID updatedBy;

    @Column(nullable = false)
    private LocalDateTime updatedAt;
}
