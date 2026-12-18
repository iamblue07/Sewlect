package com.sewlect.tryon.service;

import com.sewlect.common.time.util.UtcInstants;
import com.sewlect.catalog.entity.Product;
import com.sewlect.common.exception.BadRequestException;
import com.sewlect.common.exception.PremiumRequiredException;
import com.sewlect.common.exception.RateLimitExceededException;
import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.common.exception.ServiceUnavailableException;
import com.sewlect.common.ratelimit.RateLimiter;
import com.sewlect.common.ratelimit.domain.RateLimitUsage;
import com.sewlect.common.storage.service.StorageService;
import com.sewlect.identity.entity.User;
import com.sewlect.identity.enums.PhotoType;
import com.sewlect.identity.enums.TryonAccess;
import com.sewlect.identity.service.PhotoService;
import com.sewlect.identity.service.TryonEntitlementService;
import com.sewlect.identity.service.UserReferenceQueryService;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.service.OutfitItemQueryService;
import com.sewlect.tryon.dto.TryonPageResponse;
import com.sewlect.tryon.dto.TryonQuotaResponse;
import com.sewlect.tryon.dto.TryonStatusResponse;
import com.sewlect.tryon.dto.TryonSummaryResponse;
import com.sewlect.tryon.entity.TryonRequest;
import com.sewlect.tryon.enums.TryonRequestItemStatus;
import com.sewlect.tryon.enums.TryonRequestStatus;
import com.sewlect.tryon.properties.TryonProperties;
import com.sewlect.tryon.repository.TryonRequestItemRepository;
import com.sewlect.tryon.repository.TryonRequestRepository;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.core.task.AsyncTaskExecutor;
import org.springframework.core.task.TaskRejectedException;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor
@EnableConfigurationProperties(TryonProperties.class)
public class TryonRequestService {

    private static final String RATE_LIMIT_OPERATION_KEY = "tryon-submit";
    static final String QUEUE_FULL_MESSAGE = "The try-on queue is full - try again shortly";

    private static final Set<TryonRequestStatus> IN_FLIGHT_STATUSES =
            Set.of(TryonRequestStatus.PENDING, TryonRequestStatus.PROCESSING);

    private static final Set<TryonRequestStatus> HISTORY_STATUSES = Set.of(TryonRequestStatus.COMPLETE);

    private final OutfitItemQueryService outfitItemQueryService;
    private final RateLimiter rateLimiter;
    private final TryonPersistenceService tryonPersistenceService;
    private final TryonRequestRepository tryonRequestRepository;
    private final TryonRequestItemRepository tryonRequestItemRepository;
    private final UserReferenceQueryService userReferenceQueryService;
    private final PhotoService photoService;
    private final StorageService storageService;
    private final TryonProperties properties;
    private final Clock clock;
    private final TryonJobExecutor tryonJobExecutor;
    private final TryonEntitlementService tryonEntitlementService;

    @Qualifier("tryonExecutor")
    private final AsyncTaskExecutor tryonExecutor;

    public TryonStatusResponse submit(UUID userId, UUID outfitId, boolean fresh) {
        List<Product> orderedProducts = outfitItemQueryService.findProductsForTryon(outfitId);
        if (orderedProducts.isEmpty()) {
            throw new BadRequestException("Outfit " + outfitId + " has no try-on eligible items");
        }

        Optional<TryonRequest> inFlight = findLiveInFlight(userId, outfitId);
        if (inFlight.isPresent()) {
            TryonRequest existing = inFlight.get();
            log.info("Tryon submit for user {} outfit {} returned in-flight request {} instead of starting a new one",
                    userId, outfitId, existing.getId());
            return toStatusResponse(existing);
        }

        Optional<TryonRequest> reusable = fresh ? Optional.empty() : findReusableResult(userId, outfitId);
        if (reusable.isPresent()) {
            TryonRequest existing = reusable.get();
            log.info("Tryon submit for user {} outfit {} reused completed request {} instead of rendering again",
                    userId, outfitId, existing.getId());
            return getStatus(userId, existing.getId());
        }

        TryonAccess access = tryonEntitlementService.access(userId);
        if (access == TryonAccess.LOCKED) {
            log.info("Tryon submit for user {} outfit {} refused: Premium is required and the free render is used",
                    userId, outfitId);
            throw new PremiumRequiredException(PremiumRequiredException.TRYON_MESSAGE);
        }

        boolean consumed = rateLimiter.tryConsume(
                userId.toString(), RATE_LIMIT_OPERATION_KEY, properties.rateLimitPerHour(), Duration.ofHours(1));
        if (!consumed) {
            throw new RateLimitExceededException("Rate limit exceeded for this operation - try again later");
        }

        User user = userReferenceQueryService.getReference(userId);
        Outfit outfit = outfitItemQueryService.getReference(outfitId);
        TryonRequest tryonRequest;
        if (access == TryonAccess.PREMIUM) {
            tryonRequest = tryonPersistenceService.createPending(user, outfit, orderedProducts);
        } else {
            try {
                tryonRequest = tryonPersistenceService.createPendingWithFreeClaim(user, outfit, orderedProducts);
            } catch (PremiumRequiredException e) {
                log.info("Tryon submit for user {} outfit {} lost the free render to a concurrent submit",
                        userId, outfitId);
                return findLiveInFlight(userId, outfitId).map(this::toStatusResponse).orElseThrow(() -> e);
            }
            log.info("Tryon submit for user {} outfit {} uses the account's free render {}",
                    userId, outfitId, tryonRequest.getId());
        }
        UUID tryonRequestId = tryonRequest.getId();

        try {
            tryonExecutor.submit(() -> {
                try {
                    tryonJobExecutor.run(tryonRequestId);
                } catch (RuntimeException e) {
                    log.error("Background tryon job failed for request {}", tryonRequestId, e);
                    tryonPersistenceService.markRequestFailed(tryonRequestId, e.getMessage());
                }
            });
        } catch (TaskRejectedException e) {
            log.warn("Tryon request {} was rejected by a full executor", tryonRequestId);
            tryonPersistenceService.markRequestFailed(tryonRequestId, QUEUE_FULL_MESSAGE);
            throw new ServiceUnavailableException(QUEUE_FULL_MESSAGE);
        }

        return toStatusResponse(tryonRequest);
    }

    public TryonStatusResponse getStatus(UUID userId, UUID requestId) {
        TryonRequest tryonRequest = tryonRequestRepository.findById(requestId)
                .orElseThrow(() -> new ResourceNotFoundException("Tryon request not found: " + requestId));

        if (!tryonRequest.getUser().getId().equals(userId)) {
            throw new ResourceNotFoundException("Tryon request not found: " + requestId);
        }

        return toStatusResponse(tryonRequest);
    }

    public TryonStatusResponse findLatest(UUID userId, UUID outfitId) {
        return findLiveInFlight(userId, outfitId)
                .or(() -> findReusableResult(userId, outfitId))
                .map(this::toStatusResponse)
                .orElseThrow(() -> new ResourceNotFoundException("No try-on found for outfit " + outfitId));
    }

    public TryonQuotaResponse getQuota(UUID userId) {
        boolean freeTryonAvailable = tryonEntitlementService.access(userId) == TryonAccess.FREE_TRIAL;
        int limit = properties.rateLimitPerHour();
        RateLimitUsage usage = rateLimiter.usage(userId.toString(), RATE_LIMIT_OPERATION_KEY);
        Instant resetsAt = usage.windowRemaining() == null ? null : clock.instant().plus(usage.windowRemaining());
        return new TryonQuotaResponse(limit, Math.max(0, limit - usage.used()), resetsAt, freeTryonAvailable);
    }

    public TryonPageResponse listOwn(UUID userId, Pageable pageable) {
        Page<TryonRequest> page = tryonRequestRepository
                .findByUserIdAndStatusInOrderByCreatedAtDesc(userId, HISTORY_STATUSES, pageable);

        List<TryonSummaryResponse> items = page.getContent().stream()
                .map(this::toSummaryResponse)
                .toList();

        return new TryonPageResponse(items, page.getNumber(), page.getSize(),
                page.getTotalElements(), page.getTotalPages());
    }

    private TryonStatusResponse toStatusResponse(TryonRequest tryonRequest) {
        UUID requestId = tryonRequest.getId();
        int totalSteps = (int) tryonRequestItemRepository.countByTryonRequestId(requestId);
        int completedSteps = (int) tryonRequestItemRepository.countByTryonRequestIdAndStatus(
                requestId, TryonRequestItemStatus.COMPLETE);

        UUID currentProductId = null;
        if (tryonRequest.getStatus() == TryonRequestStatus.PROCESSING) {
            currentProductId = tryonRequestItemRepository
                    .findFirstByTryonRequestIdAndStatusOrderBySequenceOrderAsc(requestId, TryonRequestItemStatus.PENDING)
                    .map(item -> item.getProduct().getId())
                    .orElse(null);
        }

        return new TryonStatusResponse(requestId, tryonRequest.getStatus(), resultImageUrl(tryonRequest),
                tryonRequest.getErrorMessage(), totalSteps, completedSteps, currentProductId);
    }

    private TryonSummaryResponse toSummaryResponse(TryonRequest tryonRequest) {
        UUID outfitId = tryonRequest.getOutfit() != null ? tryonRequest.getOutfit().getId() : null;
        return new TryonSummaryResponse(tryonRequest.getId(), outfitId, tryonRequest.getStatus(),
                resultImageUrl(tryonRequest), UtcInstants.fromUtc(tryonRequest.getCreatedAt()),
                UtcInstants.fromUtc(tryonRequest.getCompletedAt()));
    }

    private String resultImageUrl(TryonRequest tryonRequest) {
        if (tryonRequest.getStatus() != TryonRequestStatus.COMPLETE) {
            return null;
        }
        return storageService
                .generateDownloadUrl(tryonRequest.getResultImageStorageKey(), StorageService.DEFAULT_TTL)
                .toString();
    }

    private Optional<TryonRequest> findLiveInFlight(UUID userId, UUID outfitId) {
        Optional<TryonRequest> inFlight = tryonRequestRepository
                .findFirstByUserIdAndOutfitIdAndStatusInOrderByCreatedAtDesc(userId, outfitId, IN_FLIGHT_STATUSES);
        if (inFlight.isPresent() && isStale(inFlight.get())) {
            TryonRequest existing = inFlight.get();
            log.warn("Tryon lookup for user {} outfit {} ignored abandoned in-flight request {} last updated at {}",
                    userId, outfitId, existing.getId(), existing.getUpdatedAt());
            return Optional.empty();
        }
        return inFlight;
    }

    private boolean isStale(TryonRequest tryonRequest) {
        if (tryonRequest.getUpdatedAt() == null) {
            return true;
        }
        LocalDateTime cutoff = LocalDateTime.now(clock)
                .minus(Duration.ofMillis(properties.staleInFlightThresholdMs()));
        return tryonRequest.getUpdatedAt().isBefore(cutoff);
    }

    private Optional<TryonRequest> findReusableResult(UUID userId, UUID outfitId) {
        Optional<TryonRequest> completed = tryonRequestRepository
                .findFirstByUserIdAndOutfitIdAndStatusOrderByCompletedAtDesc(
                        userId, outfitId, TryonRequestStatus.COMPLETE);
        if (completed.isEmpty() || completed.get().getCompletedAt() == null) {
            return Optional.empty();
        }

        Optional<LocalDateTime> photoLastModifiedAt = photoService.getLastModifiedAt(userId, PhotoType.FRONT);
        if (photoLastModifiedAt.isEmpty()) {
            return Optional.empty();
        }

        return completed.get().getCompletedAt().isAfter(photoLastModifiedAt.get())
                ? completed
                : Optional.empty();
    }
}
