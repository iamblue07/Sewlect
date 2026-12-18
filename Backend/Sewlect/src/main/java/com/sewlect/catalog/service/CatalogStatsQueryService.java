package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.CatalogStats;
import com.sewlect.catalog.enums.AuditReviewStatus;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.repository.CatalogAuditRepository;
import com.sewlect.catalog.repository.ProductRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.EnumMap;
import java.util.Map;

@Service
@AllArgsConstructor
public class CatalogStatsQueryService {

    private final ProductRepository productRepository;
    private final CatalogAuditRepository catalogAuditRepository;

    @Transactional(readOnly = true)
    public CatalogStats stats() {
        Map<AuditVerdict, Long> openByVerdict = new EnumMap<>(AuditVerdict.class);
        for (AuditVerdict verdict : AuditVerdict.values()) {
            openByVerdict.put(verdict, 0L);
        }
        catalogAuditRepository.countByVerdictForStatus(AuditReviewStatus.OPEN)
                .forEach(row -> openByVerdict.put(row.getVerdict(), row.getCount()));
        ProductRepository.ProductCounts counts = productRepository.countProductStates();
        return new CatalogStats(
                counts.getProducts(),
                counts.getEnriched(),
                counts.getEmbedded(),
                counts.getMissing(),
                counts.getRetired(),
                counts.getAudited(),
                counts.getAuditable(),
                openByVerdict,
                counts.getWearProfiled(),
                counts.getWearProfilable());
    }
}
