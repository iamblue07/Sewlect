package com.sewlect.common.job.entity;

import com.sewlect.common.job.enums.AdminJobStatus;
import com.sewlect.common.persistence.AuditableEntity;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.experimental.SuperBuilder;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Getter
@SuperBuilder
@NoArgsConstructor
@AllArgsConstructor
@Table(name = "admin_jobs")
public class AdminJob extends AuditableEntity {

    @Column(nullable = false)
    private String type;

    @Column(nullable = false)
    private String conflictGroup;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private AdminJobStatus status;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(nullable = false)
    private String parameters;

    @Column(nullable = false)
    private long total;

    @Column(nullable = false)
    private long processed;

    @Column(nullable = false)
    private long failed;

    @Column(nullable = false)
    private long processedAtAttemptStart;

    @Column(nullable = false)
    private int attempt;

    private UUID startedBy;

    @Column(nullable = false)
    private boolean cancelRequested;

    private String checkpoint;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(nullable = false)
    private String recentErrors;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(nullable = false)
    private String summary;

    private String errorMessage;

    private LocalDateTime startedAt;

    private LocalDateTime lastProgressAt;

    private LocalDateTime finishedAt;
}
