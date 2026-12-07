package com.sewlect.catalog.service;

import com.sewlect.catalog.enums.ProductChangeKind;
import java.util.Collection;
import java.util.UUID;

public interface ProductChangeListener {

    void productsChanged(Collection<UUID> productIds, ProductChangeKind kind);
}
