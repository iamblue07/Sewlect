package com.sewlect.identity.service;

import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.identity.entity.User;
import com.sewlect.identity.enums.Role;
import com.sewlect.identity.enums.TryonAccess;
import com.sewlect.identity.repository.UserRepository;
import org.jspecify.annotations.Nullable;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class TryonEntitlementServiceTest {

    private static final UUID USER_ID = UUID.randomUUID();
    private static final UUID REQUEST_ID = UUID.randomUUID();

    @Mock
    private UserRepository userRepository;

    private TryonEntitlementService service;

    @BeforeEach
    void setUp() {
        service = new TryonEntitlementService(userRepository);
    }

    @ParameterizedTest(name = "{0}, free render used {1} -> {2}")
    @CsvSource({
            "PREMIUM, false, PREMIUM",
            "PREMIUM, true, PREMIUM",
            "ADMIN, false, PREMIUM",
            "ADMIN, true, PREMIUM",
            "USER, false, FREE_TRIAL",
            "USER, true, LOCKED"
    })
    void access_followsTheRoleAndTheFreeRender(Role role, boolean freeUsed, TryonAccess expected) {
        when(userRepository.findById(USER_ID)).thenReturn(Optional.of(user(role, freeUsed ? REQUEST_ID : null)));

        assertThat(service.access(USER_ID)).isEqualTo(expected);
    }

    @Test
    void access_anUnknownUser_isNotFound() {
        when(userRepository.findById(USER_ID)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.access(USER_ID)).isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void claimFree_isWonOnlyWhenTheRowChanged() {
        when(userRepository.claimFreeTryon(USER_ID, REQUEST_ID)).thenReturn(1, 0);

        assertThat(service.claimFree(USER_ID, REQUEST_ID)).isTrue();
        assertThat(service.claimFree(USER_ID, REQUEST_ID)).isFalse();
    }

    @Test
    void releaseFree_reportsWhetherARenderWasGivenBack() {
        when(userRepository.releaseFreeTryon(REQUEST_ID)).thenReturn(1, 0);

        assertThat(service.releaseFree(REQUEST_ID)).isTrue();
        assertThat(service.releaseFree(REQUEST_ID)).isFalse();
    }

    private static User user(Role role, @Nullable UUID freeRequest) {
        return User.builder().id(USER_ID).email("ana@sewlect.test").passwordHash("hash").role(role)
                .freeTryonRequestId(freeRequest).build();
    }
}
