package com.sewlect.catalog.support;

import com.sewlect.catalog.enums.ProductChangeKind;
import com.sewlect.catalog.service.ProductChangeListener;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.util.List;
import java.util.Set;
import java.util.UUID;

@Slf4j
@Component
@AllArgsConstructor
public class ProductChangeNotifier {

    private final List<ProductChangeListener> listeners;

    public void notifyAfterCommit(Set<UUID> productIds, ProductChangeKind kind) {
        if (!TransactionSynchronizationManager.isSynchronizationActive()) {
            notifyNow(productIds, kind);
            return;
        }
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                notifyNow(productIds, kind);
            }
        });
    }

    private void notifyNow(Set<UUID> productIds, ProductChangeKind kind) {
        for (ProductChangeListener listener : listeners) {
            try {
                listener.productsChanged(productIds, kind);
            } catch (RuntimeException e) {
                log.warn("Product change side effects failed for {} product(s): {}", productIds.size(), e.getMessage(), e);
            }
        }
    }
}
