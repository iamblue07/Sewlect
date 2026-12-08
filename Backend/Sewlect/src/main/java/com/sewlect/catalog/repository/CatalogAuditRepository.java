package com.sewlect.catalog.repository;

import com.sewlect.catalog.entity.CatalogAudit;
import com.sewlect.catalog.enums.AuditReviewStatus;
import com.sewlect.catalog.enums.AuditVerdict;
import jakarta.persistence.LockModeType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface CatalogAuditRepository extends JpaRepository<CatalogAudit, UUID>, JpaSpecificationExecutor<CatalogAudit> {

    @Override
    @EntityGraph(attributePaths = "product")
    Page<CatalogAudit> findAll(Specification<CatalogAudit> specification, Pageable pageable);

    @EntityGraph(attributePaths = "product")
    Optional<CatalogAudit> findWithProductById(UUID id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT a FROM CatalogAudit a JOIN FETCH a.product WHERE a.id = :id")
    Optional<CatalogAudit> findForUpdate(@Param("id") UUID id);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
            UPDATE CatalogAudit a SET a.reviewStatus = :superseded, a.updatedAt = :now
            WHERE a.product.id = :productId AND a.reviewStatus = :open
            """)
    int supersedeOpen(@Param("productId") UUID productId,
                      @Param("open") AuditReviewStatus open,
                      @Param("superseded") AuditReviewStatus superseded,
                      @Param("now") LocalDateTime now);

    @Query("""
            SELECT a.verdict AS verdict, COUNT(a) AS count FROM CatalogAudit a
            WHERE a.reviewStatus = :status GROUP BY a.verdict
            """)
    List<VerdictCount> countByVerdictForStatus(@Param("status") AuditReviewStatus status);

    @Query("""
            SELECT a.id AS id, a.suggestions AS suggestions FROM CatalogAudit a
            WHERE a.reviewStatus = :status AND a.verdict = :verdict ORDER BY a.id
            """)
    List<AuditSuggestions> findSuggestions(@Param("status") AuditReviewStatus status,
                                           @Param("verdict") AuditVerdict verdict);

    @Query("""
            SELECT a.id AS id, a.scores AS scores FROM CatalogAudit a
            WHERE a.reviewStatus = :status AND a.verdict = :verdict ORDER BY a.createdAt, a.id
            """)
    List<AuditScores> findScoresOldestFirst(@Param("status") AuditReviewStatus status,
                                            @Param("verdict") AuditVerdict verdict);

    interface VerdictCount {
        AuditVerdict getVerdict();

        long getCount();
    }

    interface AuditSuggestions {
        UUID getId();

        String getSuggestions();
    }

    interface AuditScores {
        UUID getId();

        String getScores();
    }
}
