package com.sewlect.tryon.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.ai.properties.FashnProperties;
import com.sewlect.common.exception.ExternalServiceException;
import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.common.storage.properties.R2Properties;
import com.sewlect.common.storage.service.StorageService;
import com.sewlect.common.storage.support.StorageKeys;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.identity.enums.PhotoType;
import com.sewlect.identity.service.PhotoService;
import com.sewlect.tryon.entity.TryonRequest;
import com.sewlect.tryon.entity.TryonRequestItem;
import com.sewlect.tryon.properties.FashnModelProperties;
import com.sewlect.tryon.properties.TryonProperties;
import com.sewlect.tryon.repository.TryonRequestItemRepository;
import com.sewlect.tryon.repository.TryonRequestRepository;
import com.sewlect.tryon.support.TryonStepExecutor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

import java.net.URI;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import java.util.function.Supplier;

@Slf4j
@Service
@EnableConfigurationProperties({TryonProperties.class, FashnModelProperties.class})
public class TryonJobExecutor {

    private final TryonRequestRepository tryonRequestRepository;
    private final TryonRequestItemRepository tryonRequestItemRepository;
    private final TryonStepExecutor tryonStepExecutor;
    private final FashnClient fashnClient;
    private final TryonPersistenceService tryonPersistenceService;
    private final PhotoService photoService;
    private final StorageService storageService;
    private final R2Properties r2Properties;
    private final TryonProperties properties;
    private final FashnModelProperties modelProperties;
    private final FashnProperties fashnProperties;
    private final RestClient tryonResultRestClient;
    private final Clock clock;

    public TryonJobExecutor(TryonRequestRepository tryonRequestRepository,
                            TryonRequestItemRepository tryonRequestItemRepository,
                            TryonStepExecutor tryonStepExecutor, FashnClient fashnClient,
                            TryonPersistenceService tryonPersistenceService, PhotoService photoService,
                            StorageService storageService, R2Properties r2Properties, TryonProperties properties,
                            FashnModelProperties modelProperties, FashnProperties fashnProperties,
                            @Qualifier("tryonResultRestClient") RestClient tryonResultRestClient, Clock clock) {
        this.tryonRequestRepository = tryonRequestRepository;
        this.tryonRequestItemRepository = tryonRequestItemRepository;
        this.tryonStepExecutor = tryonStepExecutor;
        this.fashnClient = fashnClient;
        this.tryonPersistenceService = tryonPersistenceService;
        this.photoService = photoService;
        this.storageService = storageService;
        this.r2Properties = r2Properties;
        this.properties = properties;
        this.modelProperties = modelProperties;
        this.fashnProperties = fashnProperties;
        this.tryonResultRestClient = tryonResultRestClient;
        this.clock = clock;
    }

    public void run(UUID tryonRequestId) {
        if (!tryonPersistenceService.markRequestProcessing(tryonRequestId)) {
            log.warn("Tryon job {} skipped: request is no longer pending", tryonRequestId);
            return;
        }

        TryonRequest tryonRequest = tryonRequestRepository.findById(tryonRequestId)
                .orElseThrow(() -> new ResourceNotFoundException("Tryon request not found: " + tryonRequestId));
        List<TryonRequestItem> items = tryonRequestItemRepository.findByTryonRequestIdOrderBySequenceOrder(tryonRequestId);

        String frontPhotoStorageKey = photoService.getStorageKey(tryonRequest.getUser().getId(), PhotoType.FRONT);
        Instant jobDeadline = clock.instant().plus(Duration.ofMillis(properties.jobTimeoutMs()));

        String currentImageUrl = null;

        for (TryonRequestItem item : items) {
            if (!clock.instant().isBefore(jobDeadline)) {
                String message = "Try-on job exceeded its " + properties.jobTimeoutMs() + "ms budget";
                log.warn("Tryon job {} abandoned: {}", tryonRequestId, message);
                tryonPersistenceService.markItemFailed(item.getId());
                tryonPersistenceService.markRequestFailed(tryonRequestId, message);
                return;
            }

            String previousImageUrl = currentImageUrl;
            Supplier<String> modelImageUrlSupplier = previousImageUrl == null
                    ? () -> presignedFrontPhotoUrl(frontPhotoStorageKey)
                    : () -> previousImageUrl;
            Product product = item.getProduct();

            try {
                currentImageUrl = tryonStepExecutor.execute(
                        submitterFor(modelImageUrlSupplier, product), jobDeadline);
            } catch (ExternalServiceException e) {
                log.warn("Tryon step failed for request {} item {}: {}", tryonRequestId, item.getId(), e.getMessage());
                tryonPersistenceService.markItemFailed(item.getId());
                tryonPersistenceService.markRequestFailed(tryonRequestId, e.getMessage());
                return;
            }
            if (!tryonPersistenceService.markItemComplete(item.getId())) {
                log.warn("Tryon job {} stopped: request was terminated while item {} was running",
                        tryonRequestId, item.getId());
                return;
            }
        }

        byte[] resultBytes = downloadBytes(currentImageUrl);
        String storageKey = StorageKeys.tryonResultKey(tryonRequestId);
        storageService.store(storageKey, resultBytes, "image/" + modelProperties.outputFormat());
        if (!tryonPersistenceService.markRequestComplete(tryonRequestId, storageKey)) {
            log.warn("Tryon job {} finished after the request was terminated; result {} was not recorded",
                    tryonRequestId, storageKey);
        }
    }

    private Supplier<String> submitterFor(Supplier<String> modelImageUrlSupplier, Product product) {
        GarmentRole role = product.getGarmentRole();
        if (role == GarmentRole.FOOTWEAR || role == GarmentRole.ACCESSORY) {
            return () -> fashnClient.submitTryonMax(modelImageUrlSupplier.get(), product.getImageUrl());
        }
        return () -> fashnClient.submitTryonV16(
                modelImageUrlSupplier.get(), product.getImageUrl(), resolveCategory(role));
    }

    private String resolveCategory(GarmentRole role) {
        if (role == GarmentRole.FULL_BODY) {
            return "one-pieces";
        }
        if (role == GarmentRole.TOP || role == GarmentRole.OUTERWEAR) {
            return "tops";
        }
        return "bottoms";
    }

    private String presignedFrontPhotoUrl(String storageKey) {
        return storageService.generateDownloadUrl(storageKey, r2Properties.downloadUrlTtl()).toString();
    }

    private byte[] downloadBytes(String imageUrl) {
        Duration timeout = fashnProperties.resultDownloadTimeout();
        long startedAt = System.nanoTime();
        DownloadedResult result;
        try {
            result = tryonResultRestClient.get()
                    .uri(URI.create(imageUrl))
                    .exchange((request, response) -> new DownloadedResult(response.getStatusCode().value(),
                            response.getBody().readAllBytes()));
        } catch (RestClientException e) {
            if (Thread.currentThread().isInterrupted()) {
                throw new ExternalServiceException("Interrupted while downloading FASHN try-on result: " + imageUrl);
            }
            if (exceeded(startedAt, timeout)) {
                throw downloadTimedOut(timeout, imageUrl);
            }
            throw new ExternalServiceException(
                    "Failed to download FASHN try-on result " + imageUrl + ": " + e.getMostSpecificCause().getMessage());
        }
        if (exceeded(startedAt, timeout)) {
            throw downloadTimedOut(timeout, imageUrl);
        }
        if (result.status() != 200) {
            throw new ExternalServiceException(
                    "Failed to download FASHN try-on result, HTTP " + result.status() + ": " + imageUrl);
        }
        return result.bytes();
    }

    private static boolean exceeded(long startedAt, Duration timeout) {
        return System.nanoTime() - startedAt >= timeout.toNanos();
    }

    private static ExternalServiceException downloadTimedOut(Duration timeout, String imageUrl) {
        return new ExternalServiceException(
                "Timed out after " + timeout.toMillis() + "ms downloading FASHN try-on result: " + imageUrl);
    }

    private record DownloadedResult(int status, byte[] bytes) {
    }
}