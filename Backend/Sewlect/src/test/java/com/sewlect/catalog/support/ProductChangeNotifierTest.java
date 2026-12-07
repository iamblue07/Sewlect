package com.sewlect.catalog.support;

import com.sewlect.catalog.enums.ProductChangeKind;
import com.sewlect.catalog.service.ProductChangeListener;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;

class ProductChangeNotifierTest {

    private final ProductChangeListener failing = mock(ProductChangeListener.class);
    private final ProductChangeListener healthy = mock(ProductChangeListener.class);
    private final ProductChangeNotifier notifier = new ProductChangeNotifier(List.of(failing, healthy));
    private final Set<UUID> productIds = Set.of(UUID.randomUUID());

    @AfterEach
    void tearDown() {
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.clearSynchronization();
        }
    }

    @Test
    void insideATransaction_listenersRunOnlyAfterCommit() {
        TransactionSynchronizationManager.initSynchronization();

        notifier.notifyAfterCommit(productIds, ProductChangeKind.RETIRED);

        verifyNoInteractions(failing, healthy);
        TransactionSynchronizationManager.getSynchronizations().forEach(TransactionSynchronization::afterCommit);
        verify(healthy).productsChanged(productIds, ProductChangeKind.RETIRED);
    }

    @Test
    void aFailingListener_doesNotStopTheOthers() {
        doThrow(new IllegalStateException("redis down")).when(failing).productsChanged(productIds, ProductChangeKind.RESTORED);

        notifier.notifyAfterCommit(productIds, ProductChangeKind.RESTORED);

        verify(healthy).productsChanged(productIds, ProductChangeKind.RESTORED);
    }
}
