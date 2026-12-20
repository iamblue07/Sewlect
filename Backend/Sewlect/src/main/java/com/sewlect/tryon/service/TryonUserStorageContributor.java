package com.sewlect.tryon.service;

import com.sewlect.identity.service.UserStorageContributor;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.UUID;

@Service
@AllArgsConstructor
public class TryonUserStorageContributor implements UserStorageContributor {

    private final TryonStorageQueryService tryonStorageQueryService;

    @Override
    public List<String> storageKeys(UUID userId) {
        return tryonStorageQueryService.findResultKeys(userId);
    }
}
