package com.sewlect.admin.service;

import com.sewlect.admin.dto.AdminUserPageResponse;
import com.sewlect.admin.dto.AdminUserResponse;
import com.sewlect.admin.properties.AdminUserProperties;
import com.sewlect.admin.support.AdminResponseMapper;
import com.sewlect.identity.domain.UserSummary;
import com.sewlect.identity.enums.Role;
import com.sewlect.identity.service.UserAdministrationService;
import com.sewlect.tryon.service.TryonUsageQueryService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;

import java.time.Instant;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AdminUserServiceTest {

    private static final LocalDateTime SIGNED_UP = LocalDateTime.of(2026, 12, 1, 9, 0);

    @Mock
    private UserAdministrationService userAdministrationService;

    @Mock
    private TryonUsageQueryService tryonUsageQueryService;

    private AdminUserService service;

    @BeforeEach
    void setUp() {
        service = new AdminUserService(userAdministrationService, tryonUsageQueryService,
                new AdminUserProperties(20, 50), new AdminResponseMapper());
    }

    @Test
    void search_countsTheRendersOfThePageInOneCall() {
        UserSummary ana = summary("ana@sewlect.test", Role.PREMIUM, false);
        UserSummary bob = summary("bob@sewlect.test", Role.USER, true);
        PageRequest pageable = PageRequest.of(2, 2);
        when(userAdministrationService.search("a", pageable))
                .thenReturn(new PageImpl<>(List.of(ana, bob), pageable, 7));
        when(tryonUsageQueryService.countCompletedByUser(List.of(ana.id(), bob.id())))
                .thenReturn(Map.of(ana.id(), 4L));

        AdminUserPageResponse response = service.search("a", 2, 2);

        assertThat(response.items()).containsExactly(
                new AdminUserResponse(ana.id(), "ana@sewlect.test", "Name", Role.PREMIUM,
                        Instant.parse("2026-12-01T09:00:00Z"), 4, false),
                new AdminUserResponse(bob.id(), "bob@sewlect.test", "Name", Role.USER,
                        Instant.parse("2026-12-01T09:00:00Z"), 0, true));
        assertThat(response.page()).isEqualTo(2);
        assertThat(response.size()).isEqualTo(2);
        assertThat(response.totalElements()).isEqualTo(7);
        assertThat(response.totalPages()).isEqualTo(4);
        verify(tryonUsageQueryService).countCompletedByUser(List.of(ana.id(), bob.id()));
    }

    @Test
    void changeRole_returnsTheAccountWithItsRenders() {
        UserSummary ana = summary("ana@sewlect.test", Role.PREMIUM, false);
        UUID adminId = UUID.randomUUID();
        when(userAdministrationService.changeRole(adminId, ana.id(), Role.PREMIUM)).thenReturn(ana);
        when(tryonUsageQueryService.countCompletedByUser(List.of(ana.id()))).thenReturn(Map.of());

        AdminUserResponse response = service.changeRole(adminId, ana.id(), Role.PREMIUM);

        assertThat(response.role()).isEqualTo(Role.PREMIUM);
        assertThat(response.completedTryons()).isZero();
    }

    private static UserSummary summary(String email, Role role, boolean freeUsed) {
        return new UserSummary(UUID.randomUUID(), email, "Name", role, SIGNED_UP, freeUsed);
    }
}
