package com.sewlect.identity.repository;

import com.sewlect.identity.domain.UserSummary;
import com.sewlect.identity.entity.User;
import jakarta.persistence.LockModeType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;
import java.util.UUID;

public interface UserRepository extends JpaRepository<User, UUID> {

    char LIKE_ESCAPE = '!';

    Optional<User> findByEmail(String email);
    boolean existsByEmail(String email);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT u FROM User u WHERE u.id = :id")
    Optional<User> findForUpdate(@Param("id") UUID id);

    @Query(value = """
            SELECT new com.sewlect.identity.domain.UserSummary(u.id, u.email, p.displayName, u.role, u.createdAt,
                CASE WHEN u.freeTryonRequestId IS NULL THEN false ELSE true END)
            FROM User u LEFT JOIN UserProfile p ON p.userId = u.id
            WHERE u.email LIKE :pattern ESCAPE '!'
            ORDER BY u.email, u.id
            """,
            countQuery = "SELECT count(u) FROM User u WHERE u.email LIKE :pattern ESCAPE '!'")
    Page<UserSummary> searchByEmailPattern(@Param("pattern") String pattern, Pageable pageable);

    @Modifying(flushAutomatically = true)
    @Query(value = """
            UPDATE users SET free_tryon_request_id = :requestId
            WHERE id = :userId AND free_tryon_request_id IS NULL
            """, nativeQuery = true)
    int claimFreeTryon(@Param("userId") UUID userId, @Param("requestId") UUID requestId);

    @Modifying(flushAutomatically = true)
    @Query(value = "UPDATE users SET free_tryon_request_id = NULL WHERE free_tryon_request_id = :requestId",
            nativeQuery = true)
    int releaseFreeTryon(@Param("requestId") UUID requestId);
}
