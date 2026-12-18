package com.sewlect.tryon.service;

import com.sewlect.tryon.enums.TryonRequestStatus;
import com.sewlect.tryon.repository.TryonRequestRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collection;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@Service
@AllArgsConstructor
public class TryonUsageQueryService {

    private final TryonRequestRepository tryonRequestRepository;

    @Transactional(readOnly = true)
    public Map<UUID, Long> countCompletedByUser(Collection<UUID> userIds) {
        if (userIds.isEmpty()) {
            return Map.of();
        }
        Map<UUID, Long> counts = new HashMap<>();
        tryonRequestRepository.countByUserIdsAndStatus(userIds, TryonRequestStatus.COMPLETE)
                .forEach(row -> counts.put(row.getUserId(), row.getCount()));
        return counts;
    }
}
