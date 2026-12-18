package com.sewlect.identity.service;

import com.sewlect.common.exception.ConflictException;
import com.sewlect.common.exception.FieldValidationException;
import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.identity.domain.UserSummary;
import com.sewlect.identity.entity.User;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.enums.Role;
import com.sewlect.identity.repository.UserProfileRepository;
import com.sewlect.identity.repository.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class UserAdministrationServiceTest {

    private static final UUID ADMIN_ID = UUID.randomUUID();
    private static final UUID TARGET_ID = UUID.randomUUID();

    @Mock
    private UserRepository userRepository;

    @Mock
    private UserProfileRepository userProfileRepository;

    @Mock
    private SecurityEventLogger securityEventLogger;

    private UserAdministrationService service;

    @BeforeEach
    void setUp() {
        service = new UserAdministrationService(userRepository, userProfileRepository, securityEventLogger);
    }

    @ParameterizedTest(name = "\"{0}\" -> \"{1}\"")
    @CsvSource(value = {
            "ana|ana%",
            "  Ana@Sewlect  |ana@sewlect%",
            "|%",
            "a_b|a!_b%",
            "50%|50!%%",
            "x!y|x!!y%",
            "!_%|!!!_!%%"
    }, delimiter = '|', ignoreLeadingAndTrailingWhitespace = false)
    void likePrefix_lowerCasesTrimsAndEscapesWildcards(String query, String expected) {
        assertThat(UserAdministrationService.likePrefix(query == null ? "" : query)).isEqualTo(expected);
    }

    @Test
    void search_queriesWithTheEscapedPattern() {
        PageRequest pageable = PageRequest.of(1, 20);
        Page<UserSummary> page = new PageImpl<>(List.of(), pageable, 0);
        when(userRepository.searchByEmailPattern("a!_b%", pageable)).thenReturn(page);

        assertThat(service.search(" A_b ", pageable)).isSameAs(page);
    }

    @Test
    void changeRole_grantsPremiumAndLogsTheChange() {
        User user = user(Role.USER);
        when(userRepository.findForUpdate(TARGET_ID)).thenReturn(Optional.of(user));
        when(userProfileRepository.findById(TARGET_ID))
                .thenReturn(Optional.of(UserProfile.builder().userId(TARGET_ID).displayName("Ana").build()));

        UserSummary summary = service.changeRole(ADMIN_ID, TARGET_ID, Role.PREMIUM);

        assertThat(user.getRole()).isEqualTo(Role.PREMIUM);
        assertThat(summary.role()).isEqualTo(Role.PREMIUM);
        assertThat(summary.displayName()).isEqualTo("Ana");
        assertThat(summary.freeTryonUsed()).isFalse();
        verify(securityEventLogger).userRoleChanged(ADMIN_ID, TARGET_ID, "USER", "PREMIUM");
    }

    @Test
    void changeRole_removesPremiumAndReportsTheUsedFreeRender() {
        User user = user(Role.PREMIUM);
        user.setFreeTryonRequestId(UUID.randomUUID());
        when(userRepository.findForUpdate(TARGET_ID)).thenReturn(Optional.of(user));
        when(userProfileRepository.findById(TARGET_ID)).thenReturn(Optional.empty());

        UserSummary summary = service.changeRole(ADMIN_ID, TARGET_ID, Role.USER);

        assertThat(summary.role()).isEqualTo(Role.USER);
        assertThat(summary.displayName()).isNull();
        assertThat(summary.freeTryonUsed()).isTrue();
        verify(securityEventLogger).userRoleChanged(ADMIN_ID, TARGET_ID, "PREMIUM", "USER");
    }

    @Test
    void changeRole_toTheSameRole_logsNothing() {
        when(userRepository.findForUpdate(TARGET_ID)).thenReturn(Optional.of(user(Role.PREMIUM)));
        when(userProfileRepository.findById(TARGET_ID)).thenReturn(Optional.empty());

        assertThat(service.changeRole(ADMIN_ID, TARGET_ID, Role.PREMIUM).role()).isEqualTo(Role.PREMIUM);

        verify(securityEventLogger, never()).userRoleChanged(any(), any(), any(), any());
    }

    @Test
    void changeRole_toAdmin_isAFieldErrorBeforeAnyLookup() {
        assertThatThrownBy(() -> service.changeRole(ADMIN_ID, TARGET_ID, Role.ADMIN))
                .isInstanceOfSatisfying(FieldValidationException.class, exception ->
                        assertThat(exception.getFieldErrors()).containsKey(UserAdministrationService.ROLE_FIELD));

        verifyNoInteractions(userRepository, securityEventLogger);
    }

    @Test
    void changeRole_anUnknownAccount_isNotFound() {
        when(userRepository.findForUpdate(TARGET_ID)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.changeRole(ADMIN_ID, TARGET_ID, Role.PREMIUM))
                .isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void changeRole_ofAnAdmin_isAConflict() {
        User admin = user(Role.ADMIN);
        when(userRepository.findForUpdate(TARGET_ID)).thenReturn(Optional.of(admin));

        assertThatThrownBy(() -> service.changeRole(ADMIN_ID, TARGET_ID, Role.USER))
                .isInstanceOf(ConflictException.class);

        assertThat(admin.getRole()).isEqualTo(Role.ADMIN);
        verifyNoInteractions(securityEventLogger);
    }

    @Test
    void changeRole_ofTheCaller_isAConflict() {
        User self = User.builder().id(ADMIN_ID).email("admin@sewlect.test").passwordHash("hash").role(Role.ADMIN)
                .build();
        when(userRepository.findForUpdate(ADMIN_ID)).thenReturn(Optional.of(self));

        assertThatThrownBy(() -> service.changeRole(ADMIN_ID, ADMIN_ID, Role.USER))
                .isInstanceOf(ConflictException.class)
                .hasMessageContaining("your own role");
    }

    private static User user(Role role) {
        return User.builder().id(TARGET_ID).email("ana@sewlect.test").passwordHash("hash").role(role).build();
    }
}
