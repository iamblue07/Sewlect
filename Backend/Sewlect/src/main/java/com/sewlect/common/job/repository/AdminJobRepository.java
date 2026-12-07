package com.sewlect.common.job.repository;

import com.sewlect.common.job.entity.AdminJob;
import com.sewlect.common.job.enums.AdminJobStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface AdminJobRepository extends JpaRepository<AdminJob, UUID> {

    Optional<AdminJob> findFirstByConflictGroupAndStatusIn(String conflictGroup, Collection<AdminJobStatus> statuses);

    boolean existsByConflictGroupAndStatusIn(String conflictGroup, Collection<AdminJobStatus> statuses);

    List<AdminJob> findByStatusInOrderByCreatedAtAsc(Collection<AdminJobStatus> statuses);

    Page<AdminJob> findAllByOrderByCreatedAtDescIdDesc(Pageable pageable);

    Page<AdminJob> findByStatusOrderByCreatedAtDescIdDesc(AdminJobStatus status, Pageable pageable);

    Page<AdminJob> findByTypeInOrderByCreatedAtDescIdDesc(Collection<String> types, Pageable pageable);

    Page<AdminJob> findByStatusAndTypeInOrderByCreatedAtDescIdDesc(AdminJobStatus status, Collection<String> types,
                                                                    Pageable pageable);

    @Query("SELECT j.cancelRequested FROM AdminJob j WHERE j.id = :id")
    Optional<Boolean> findCancelRequestedById(@Param("id") UUID id);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
            UPDATE AdminJob j
            SET j.status = :running, j.startedAt = :now, j.lastProgressAt = :now, j.updatedAt = :now,
                j.processedAtAttemptStart = j.processed, j.failed = 0
            WHERE j.id = :id AND j.status = :queued
            """)
    int markRunning(@Param("id") UUID id,
                    @Param("queued") AdminJobStatus queued,
                    @Param("running") AdminJobStatus running,
                    @Param("now") LocalDateTime now);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
            UPDATE AdminJob j
            SET j.processed = :processed, j.failed = :failed, j.checkpoint = :checkpoint,
                j.recentErrors = :recentErrors, j.summary = :summary,
                j.lastProgressAt = :now, j.updatedAt = :now
            WHERE j.id = :id AND j.status IN :inProgress
            """)
    int saveProgress(@Param("id") UUID id,
                     @Param("processed") long processed,
                     @Param("failed") long failed,
                     @Param("checkpoint") String checkpoint,
                     @Param("recentErrors") String recentErrors,
                     @Param("summary") String summary,
                     @Param("inProgress") Collection<AdminJobStatus> inProgress,
                     @Param("now") LocalDateTime now);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
            UPDATE AdminJob j
            SET j.lastProgressAt = :now, j.updatedAt = :now
            WHERE j.id = :id AND j.status IN :inProgress
            """)
    int touch(@Param("id") UUID id,
              @Param("inProgress") Collection<AdminJobStatus> inProgress,
              @Param("now") LocalDateTime now);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
            UPDATE AdminJob j
            SET j.status = :target, j.finishedAt = :now, j.updatedAt = :now, j.errorMessage = :errorMessage
            WHERE j.id = :id AND j.status IN :expected
            """)
    int finish(@Param("id") UUID id,
               @Param("expected") Collection<AdminJobStatus> expected,
               @Param("target") AdminJobStatus target,
               @Param("errorMessage") String errorMessage,
               @Param("now") LocalDateTime now);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
            UPDATE AdminJob j
            SET j.status = :cancelling, j.cancelRequested = true, j.updatedAt = :now
            WHERE j.id = :id AND j.status = :running
            """)
    int requestCancel(@Param("id") UUID id,
                      @Param("running") AdminJobStatus running,
                      @Param("cancelling") AdminJobStatus cancelling,
                      @Param("now") LocalDateTime now);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
            UPDATE AdminJob j
            SET j.status = :queued, j.attempt = j.attempt + 1, j.cancelRequested = false,
                j.finishedAt = NULL, j.errorMessage = NULL, j.updatedAt = :now
            WHERE j.id = :id AND j.status IN :resumable
            """)
    int requeue(@Param("id") UUID id,
                @Param("resumable") Collection<AdminJobStatus> resumable,
                @Param("queued") AdminJobStatus queued,
                @Param("now") LocalDateTime now);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
            UPDATE AdminJob j
            SET j.status = :target, j.finishedAt = :finishedAt, j.updatedAt = :now
            WHERE j.status IN :expected
            """)
    int transitionAll(@Param("expected") Collection<AdminJobStatus> expected,
                      @Param("target") AdminJobStatus target,
                      @Param("finishedAt") LocalDateTime finishedAt,
                      @Param("now") LocalDateTime now);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
            UPDATE AdminJob j
            SET j.status = :target, j.finishedAt = :finishedAt, j.updatedAt = :now
            WHERE j.status = :expected AND j.lastProgressAt < :cutoff
            """)
    int transitionStale(@Param("expected") AdminJobStatus expected,
                        @Param("target") AdminJobStatus target,
                        @Param("cutoff") LocalDateTime cutoff,
                        @Param("finishedAt") LocalDateTime finishedAt,
                        @Param("now") LocalDateTime now);
}
