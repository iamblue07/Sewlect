package com.sewlect.admin.service;

import com.sewlect.admin.dto.AdminUserPageResponse;
import com.sewlect.admin.dto.AdminUserResponse;
import com.sewlect.common.time.util.UtcInstants;
import com.sewlect.identity.domain.UserSummary;
import com.sewlect.identity.enums.Role;
import com.sewlect.identity.service.UserAdministrationService;
import com.sewlect.tryon.service.TryonUsageQueryService;
import lombok.AllArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
@AllArgsConstructor
public class AdminUserService {

    private final UserAdministrationService userAdministrationService;
    private final TryonUsageQueryService tryonUsageQueryService;

    public AdminUserPageResponse search(String query, Pageable pageable) {
        Page<UserSummary> page = userAdministrationService.search(query, pageable);
        Map<UUID, Long> completed = tryonUsageQueryService.countCompletedByUser(
                page.getContent().stream().map(UserSummary::id).toList());
        List<AdminUserResponse> items = page.getContent().stream()
                .map(user -> toResponse(user, completed.getOrDefault(user.id(), 0L)))
                .toList();
        return new AdminUserPageResponse(items, page.getNumber(), page.getSize(), page.getTotalElements(),
                page.getTotalPages());
    }

    public AdminUserResponse changeRole(UUID adminId, UUID userId, Role role) {
        UserSummary user = userAdministrationService.changeRole(adminId, userId, role);
        Map<UUID, Long> completed = tryonUsageQueryService.countCompletedByUser(List.of(userId));
        return toResponse(user, completed.getOrDefault(userId, 0L));
    }

    private AdminUserResponse toResponse(UserSummary user, long completedTryons) {
        return new AdminUserResponse(user.id(), user.email(), user.displayName(), user.role(),
                UtcInstants.fromUtc(user.createdAt()), completedTryons, user.freeTryonUsed());
    }
}
