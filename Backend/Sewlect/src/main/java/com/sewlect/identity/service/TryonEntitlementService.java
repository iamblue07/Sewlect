package com.sewlect.identity.service;

import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.identity.entity.User;
import com.sewlect.identity.enums.TryonAccess;
import com.sewlect.identity.repository.UserRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
@AllArgsConstructor
public class TryonEntitlementService {

    private final UserRepository userRepository;

    @Transactional(readOnly = true)
    public TryonAccess access(UUID userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found: " + userId));
        if (user.getRole().mayRenderTryons()) {
            return TryonAccess.PREMIUM;
        }
        return user.getFreeTryonRequestId() == null ? TryonAccess.FREE_TRIAL : TryonAccess.LOCKED;
    }

    @Transactional(propagation = Propagation.MANDATORY)
    public boolean claimFree(UUID userId, UUID requestId) {
        return userRepository.claimFreeTryon(userId, requestId) == 1;
    }

    @Transactional
    public boolean releaseFree(UUID requestId) {
        return userRepository.releaseFreeTryon(requestId) > 0;
    }
}
