package com.sewlect.catalog.service;

import com.sewlect.catalog.enums.ProductChangeKind;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.support.ProductChangeNotifier;
import com.sewlect.common.logging.support.SecurityEventLogger;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ProductRetirementServiceTest {

    private static final Clock CLOCK = Clock.fixed(Instant.parse("2026-12-06T10:00:00Z"), ZoneOffset.UTC);

    @Mock
    private ProductRepository productRepository;

    @Mock
    private ProductChangeNotifier productChangeNotifier;

    @Mock
    private SecurityEventLogger securityEventLogger;

    private ProductRetirementService service;
    private final UUID adminId = UUID.randomUUID();
    private Product product;

    @BeforeEach
    void setUp() {
        service = new ProductRetirementService(productRepository, productChangeNotifier, securityEventLogger, CLOCK);
        product = Product.builder().id(UUID.randomUUID()).build();
        when(productRepository.findById(product.getId())).thenReturn(Optional.of(product));
    }

    @Test
    void retire_marksTheProductAndDropsUnseenFeedEntriesAfterCommit() {
        service.retire(product.getId(), adminId);

        assertThat(product.isRetired()).isTrue();
        assertThat(product.getRetiredAt()).isEqualTo(LocalDateTime.of(2026, 12, 6, 10, 0));
        assertThat(product.getRetiredBy()).isEqualTo(adminId);
        verify(productChangeNotifier).notifyAfterCommit(Set.of(product.getId()), ProductChangeKind.RETIRED);
        verify(securityEventLogger).productRetired(adminId, product.getId());
    }

    @Test
    void retire_alreadyRetired_isANoOp() {
        product.setRetiredAt(LocalDateTime.of(2026, 1, 1, 0, 0));

        service.retire(product.getId(), adminId);

        verify(productChangeNotifier, never()).notifyAfterCommit(any(), any());
    }

    @Test
    void restore_clearsTheRetirementAndEvictsViewsWithoutDroppingFeedEntries() {
        product.setRetiredAt(LocalDateTime.of(2026, 1, 1, 0, 0));
        product.setRetiredBy(adminId);

        service.restore(product.getId(), adminId);

        assertThat(product.isRetired()).isFalse();
        assertThat(product.getRetiredBy()).isNull();
        verify(productChangeNotifier).notifyAfterCommit(Set.of(product.getId()), ProductChangeKind.RESTORED);
        verify(securityEventLogger).productRestored(adminId, product.getId());
    }
}
