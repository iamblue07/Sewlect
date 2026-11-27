package com.sewlect.tryon.service;

import com.sewlect.tryon.repository.TryonRequestRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.UUID;

@Service
@AllArgsConstructor
public class TryonStorageQueryService {

    private final TryonRequestRepository tryonRequestRepository;

    public List<String> findResultKeys(UUID userId) {
        return tryonRequestRepository.findByUserIdAndResultImageStorageKeyIsNotNull(userId).stream()
                .map(TryonRequestRepository.ResultImageStorageKey::getResultImageStorageKey)
                .toList();
    }
}
