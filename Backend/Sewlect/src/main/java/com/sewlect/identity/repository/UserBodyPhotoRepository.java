package com.sewlect.identity.repository;

import com.sewlect.identity.enums.PhotoType;
import com.sewlect.identity.entity.UserBodyPhoto;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface UserBodyPhotoRepository extends JpaRepository<UserBodyPhoto, UUID> {

    Optional<UserBodyPhoto> findByUserIdAndPhotoType(UUID userId, PhotoType photoType);
    List<UserBodyPhoto> findAllByUserId(UUID userId);
    boolean existsByUserIdAndPhotoType(UUID userId, PhotoType photoType);

    @Transactional
    @Modifying(clearAutomatically = true, flushAutomatically = true)
    @Query(value = """
            INSERT INTO user_body_photos (id, user_id, photo_type, storage_key, created_at, updated_at)
            VALUES (gen_random_uuid(), :userId, :photoType, :storageKey, :uploadedAt, :uploadedAt)
            ON CONFLICT (user_id, photo_type)
            DO UPDATE SET storage_key = EXCLUDED.storage_key, updated_at = EXCLUDED.updated_at
            """, nativeQuery = true)
    void upsertUpload(@Param("userId") UUID userId, @Param("photoType") String photoType,
                      @Param("storageKey") String storageKey, @Param("uploadedAt") LocalDateTime uploadedAt);
}
