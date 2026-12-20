package com.sewlect.admin.service;

import com.sewlect.admin.dto.AdminUserPageResponse;
import com.sewlect.admin.dto.AdminUserResponse;
import com.sewlect.admin.properties.AdminUserProperties;
import com.sewlect.admin.support.AdminResponseMapper;
import com.sewlect.common.persistence.support.PageSizes;
import com.sewlect.common.persistence.support.PageRequests;
import com.sewlect.identity.domain.UserSummary;
import com.sewlect.identity.enums.Role;
import com.sewlect.identity.service.UserAdministrationService;
import com.sewlect.tryon.service.TryonUsageQueryService;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
@AllArgsConstructor
@EnableConfigurationProperties(AdminUserProperties.class)
public class AdminUserService {

    private final UserAdministrationService userAdministrationService;
    private final TryonUsageQueryService tryonUsageQueryService;
    private final AdminUserProperties properties;
    private final AdminResponseMapper responseMapper;

    public AdminUserPageResponse search(String query, int pageNumber, @Nullable Integer size) {
        Pageable pageable = PageRequests.of(pageNumber, PageSizes.clamp(size, properties.pageLimits()));
        Page<UserSummary> page = userAdministrationService.search(query, pageable);
        Map<UUID, Long> completed = tryonUsageQueryService.countCompletedByUser(
                page.getContent().stream().map(UserSummary::id).toList());
        List<AdminUserResponse> items = page.getContent().stream()
                .map(user -> responseMapper.toUser(user, completed.getOrDefault(user.id(), 0L)))
                .toList();
        return new AdminUserPageResponse(items, page.getNumber(), page.getSize(), page.getTotalElements(),
                page.getTotalPages());
    }

    public AdminUserResponse changeRole(UUID adminId, UUID userId, Role role) {
        UserSummary user = userAdministrationService.changeRole(adminId, userId, role);
        Map<UUID, Long> completed = tryonUsageQueryService.countCompletedByUser(List.of(userId));
        return responseMapper.toUser(user, completed.getOrDefault(userId, 0L));
    }
}
