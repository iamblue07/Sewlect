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
import lombok.AllArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Service
@AllArgsConstructor
public class UserAdministrationService {

    public static final Set<Role> ASSIGNABLE_ROLES = Set.of(Role.USER, Role.PREMIUM);
    public static final String ROLE_FIELD = "role";

    private final UserRepository userRepository;
    private final UserProfileRepository userProfileRepository;
    private final SecurityEventLogger securityEventLogger;

    @Transactional(readOnly = true)
    public Page<UserSummary> search(String emailPrefix, Pageable pageable) {
        return userRepository.searchByEmailPattern(likePrefix(emailPrefix), pageable);
    }

    @Transactional
    public UserSummary changeRole(UUID actorId, UUID targetId, Role role) {
        if (!ASSIGNABLE_ROLES.contains(role)) {
            throw new FieldValidationException(Map.of(ROLE_FIELD, "must be USER or PREMIUM"));
        }
        User user = userRepository.findForUpdate(targetId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found: " + targetId));
        if (user.getId().equals(actorId)) {
            throw new ConflictException("You can't change your own role");
        }
        if (user.getRole() == Role.ADMIN) {
            throw new ConflictException("An ADMIN account's role can't be changed here");
        }
        Role previous = user.getRole();
        if (previous != role) {
            user.setRole(role);
            securityEventLogger.userRoleChanged(actorId, targetId, previous.name(), role.name());
        }
        return summaryOf(user);
    }

    public static String normalizePrefix(String query) {
        return query.strip().toLowerCase(Locale.ROOT);
    }

    static String likePrefix(String query) {
        String prefix = normalizePrefix(query);
        StringBuilder pattern = new StringBuilder(prefix.length() + 1);
        for (char character : prefix.toCharArray()) {
            if (character == UserRepository.LIKE_ESCAPE || character == '%' || character == '_') {
                pattern.append(UserRepository.LIKE_ESCAPE);
            }
            pattern.append(character);
        }
        return pattern.append('%').toString();
    }

    private UserSummary summaryOf(User user) {
        String displayName = userProfileRepository.findById(user.getId())
                .map(UserProfile::getDisplayName)
                .orElse(null);
        return new UserSummary(user.getId(), user.getEmail(), displayName, user.getRole(), user.getCreatedAt(),
                user.getFreeTryonRequestId() != null);
    }
}
