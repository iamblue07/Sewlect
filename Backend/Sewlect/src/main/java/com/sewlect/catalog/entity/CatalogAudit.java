package com.sewlect.catalog.entity;

import com.sewlect.catalog.enums.AuditReviewStatus;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.common.persistence.AuditableEntity;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.experimental.SuperBuilder;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Getter
@Setter
@SuperBuilder
@NoArgsConstructor
@AllArgsConstructor
@Table(name = "catalog_audits")
public class CatalogAudit extends AuditableEntity {

    private UUID jobId;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @Column(nullable = false)
    private String classifierModel;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(nullable = false)
    private String thresholds;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(nullable = false)
    private String scores;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(nullable = false)
    private String suggestions;

    @Column(nullable = false, precision = 6, scale = 4)
    private BigDecimal score;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private AuditVerdict verdict;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private AuditReviewStatus reviewStatus;

    @JdbcTypeCode(SqlTypes.JSON)
    private String appliedChanges;

    private UUID reviewedBy;

    private LocalDateTime reviewedAt;
}
