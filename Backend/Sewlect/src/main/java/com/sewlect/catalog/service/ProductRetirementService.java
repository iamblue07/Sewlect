package com.sewlect.catalog.service;

import com.sewlect.catalog.enums.ProductChangeKind;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.support.ProductChangeNotifier;
import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.common.logging.support.SecurityEventLogger;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Set;
import java.util.UUID;

@Service
@AllArgsConstructor
public class ProductRetirementService {

    private final ProductRepository productRepository;
    private final ProductChangeNotifier productChangeNotifier;
    private final SecurityEventLogger securityEventLogger;
    private final Clock clock;

    @Transactional
    public void retire(UUID productId, @Nullable UUID adminId) {
        Product product = load(productId);
        if (product.isRetired()) {
            return;
        }
        product.setRetiredAt(LocalDateTime.now(clock));
        product.setRetiredBy(adminId);
        productChangeNotifier.notifyAfterCommit(Set.of(productId), ProductChangeKind.RETIRED);
        securityEventLogger.productRetired(adminId, productId);
    }

    @Transactional
    public void restore(UUID productId, UUID adminId) {
        Product product = load(productId);
        if (!product.isRetired()) {
            return;
        }
        product.setRetiredAt(null);
        product.setRetiredBy(null);
        productChangeNotifier.notifyAfterCommit(Set.of(productId), ProductChangeKind.RESTORED);
        securityEventLogger.productRestored(adminId, productId);
    }

    @Transactional(readOnly = true)
    public List<UUID> findRetiredIds() {
        return productRepository.findRetiredIds();
    }

    private Product load(UUID productId) {
        return productRepository.findById(productId)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found: " + productId));
    }
}
