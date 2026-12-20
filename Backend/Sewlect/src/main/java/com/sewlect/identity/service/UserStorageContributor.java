package com.sewlect.identity.service;

import java.util.List;
import java.util.UUID;

public interface UserStorageContributor {

    List<String> storageKeys(UUID userId);
}
