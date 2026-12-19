package com.sewlect.identity.service;

import com.sewlect.common.exception.BadRequestException;
import com.sewlect.common.exception.FieldValidationException;
import com.sewlect.common.taxonomy.repository.StyleTagRepository;
import com.sewlect.identity.dto.StyleTagResponse;
import com.sewlect.identity.dto.UserProfileResponse;
import com.sewlect.identity.dto.UserProfileUpdateRequest;
import com.sewlect.common.taxonomy.entity.StyleTag;
import com.sewlect.identity.entity.User;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.entity.UserStylePreference;
import com.sewlect.identity.enums.ClearableProfileField;
import com.sewlect.identity.enums.FeedPreferenceChange;
import com.sewlect.identity.enums.Sex;
import com.sewlect.identity.repository.*;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.EnumSet;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@AllArgsConstructor
@Service
public class ProfileService {

    private static final String CLEARED_AND_SET = "can't be both cleared and set in the same request";

   private final UserRepository userRepository;
   private final UserProfileRepository userProfileRepository;
   private final StyleTagRepository styleTagRepository;
   private final UserStylePreferenceRepository userStylePreferenceRepository;
   private final List<FeedPreferenceListener> feedPreferenceListeners;

    @Transactional(readOnly = true)
    public UserProfileResponse getProfile(UUID userId) {
        UserProfile profile = loadProfile(userId);
        return toResponse(profile, currentStyleTags(userId), null);
    }

    @Transactional
    public UserProfileResponse updateProfile(UUID userId, UserProfileUpdateRequest request) {
        Set<ClearableProfileField> cleared = clearedFields(request);
        rejectFieldsBothClearedAndSet(request, cleared);
        UserProfile profile = loadProfile(userId);
        BigDecimal previousBudget = profile.getAverageBudgetPerOutfit();

        if (request.displayName() != null) {
            profile.setDisplayName(request.displayName());
        }
        if (request.birthDate() != null) {
            profile.setBirthDate(request.birthDate());
        }
        if (request.sex() != null) {
            applySex(profile, request.sex());
        }
        if (request.heightCm() != null) {
            profile.setHeightCm(request.heightCm());
        }
        if (request.weightKg() != null) {
            profile.setWeightKg(request.weightKg());
        }
        if (request.footLengthCm() != null) {
            profile.setFootLengthCm(request.footLengthCm());
        }
        if (request.averageBudgetPerOutfit() != null) {
            profile.setAverageBudgetPerOutfit(request.averageBudgetPerOutfit());
        }
        if (request.currency() != null) {
            profile.setCurrency(request.currency());
        }
        cleared.forEach(field -> clear(profile, field));
        boolean seasonChanged = request.matchCurrentSeason() != null
                && request.matchCurrentSeason() != profile.isMatchCurrentSeason();
        if (seasonChanged) {
            profile.setMatchCurrentSeason(request.matchCurrentSeason());
        }

        userProfileRepository.save(profile);
        boolean budgetChanged = !sameAmount(previousBudget, profile.getAverageBudgetPerOutfit());
        boolean feedCleared = false;
        if (seasonChanged) {
            feedCleared = announce(userId, FeedPreferenceChange.SEASON);
        } else if (budgetChanged) {
            feedCleared = announce(userId, FeedPreferenceChange.BUDGET);
        }

        return toResponse(profile, currentStyleTags(userId), feedCleared);
    }

    @Transactional
    public List<StyleTagResponse> updateStylePreferences(UUID userId, List<UUID> styleTagIds) {
        Set<UUID> requestedIds = new LinkedHashSet<>(styleTagIds);

        List<StyleTag> foundTags = styleTagRepository.findAllById(requestedIds);
        if (foundTags.size() != requestedIds.size()) {
            Set<UUID> foundIds = foundTags.stream().map(StyleTag::getId).collect(Collectors.toSet());
            Set<UUID> missingIds = new LinkedHashSet<>(requestedIds);
            missingIds.removeAll(foundIds);
            throw new BadRequestException("Unknown style tag ids: " + missingIds);
        }

        Set<UUID> previousIds = userStylePreferenceRepository.findStyleTagsByUserId(userId).stream()
                .map(StyleTag::getId)
                .collect(Collectors.toSet());

        userStylePreferenceRepository.deleteAllByUserId(userId);

        User userRef = userRepository.getReferenceById(userId);
        List<UserStylePreference> preferences = foundTags.stream()
                .map(tag -> toPreference(userRef, tag))
                .toList();
        userStylePreferenceRepository.saveAll(preferences);

        if (!previousIds.equals(requestedIds)) {
            announce(userId, previousIds.isEmpty()
                    ? FeedPreferenceChange.FIRST_STYLES
                    : FeedPreferenceChange.STYLES);
        }

        return foundTags.stream()
                .map(tag -> new StyleTagResponse(tag.getId(), tag.getName()))
                .toList();
    }

    private UserStylePreference toPreference(User userRef, StyleTag tag) {
        return UserStylePreference.builder()
                .user(userRef)
                .styleTag(tag)
                .build();
    }

    private void applySex(UserProfile profile, Sex requested) {
        if (profile.getSex() == null) {
            profile.setSex(requested);
            return;
        }
        if (profile.getSex() != requested) {
            throw new BadRequestException("Sex can only be set once and cannot be changed afterwards");
        }
    }

    private Set<ClearableProfileField> clearedFields(UserProfileUpdateRequest request) {
        if (request.clear() == null) {
            return EnumSet.noneOf(ClearableProfileField.class);
        }
        return request.clear().stream()
                .filter(Objects::nonNull)
                .collect(Collectors.toCollection(() -> EnumSet.noneOf(ClearableProfileField.class)));
    }

    private void rejectFieldsBothClearedAndSet(UserProfileUpdateRequest request, Set<ClearableProfileField> cleared) {
        Map<String, String> fieldErrors = new LinkedHashMap<>();
        for (ClearableProfileField field : cleared) {
            if (isSet(request, field)) {
                fieldErrors.put(field.jsonName(), CLEARED_AND_SET);
            }
        }
        if (!fieldErrors.isEmpty()) {
            throw new FieldValidationException(fieldErrors);
        }
    }

    private boolean isSet(UserProfileUpdateRequest request, ClearableProfileField field) {
        return switch (field) {
            case AVERAGE_BUDGET_PER_OUTFIT -> request.averageBudgetPerOutfit() != null;
            case HEIGHT_CM -> request.heightCm() != null;
            case WEIGHT_KG -> request.weightKg() != null;
            case FOOT_LENGTH_CM -> request.footLengthCm() != null;
            case BIRTH_DATE -> request.birthDate() != null;
        };
    }

    private void clear(UserProfile profile, ClearableProfileField field) {
        switch (field) {
            case AVERAGE_BUDGET_PER_OUTFIT -> profile.setAverageBudgetPerOutfit(null);
            case HEIGHT_CM -> profile.setHeightCm(null);
            case WEIGHT_KG -> profile.setWeightKg(null);
            case FOOT_LENGTH_CM -> profile.setFootLengthCm(null);
            case BIRTH_DATE -> profile.setBirthDate(null);
        }
    }

    private UserProfile loadProfile(UUID userId) {
        return userProfileRepository.findById(userId)
                .orElseThrow(() -> new IllegalStateException(
                        "Authenticated user has no profile row: " + userId));
    }

    private List<StyleTagResponse> currentStyleTags(UUID userId) {
        return userStylePreferenceRepository.findStyleTagsByUserId(userId).stream()
                .map(tag -> new StyleTagResponse(tag.getId(), tag.getName()))
                .toList();
    }

    private boolean announce(UUID userId, FeedPreferenceChange change) {
        boolean cleared = false;
        for (FeedPreferenceListener listener : feedPreferenceListeners) {
            cleared |= listener.feedPreferencesChanged(userId, change);
        }
        return cleared;
    }

    private static boolean sameAmount(@Nullable BigDecimal first, @Nullable BigDecimal second) {
        return first == null || second == null ? first == second : first.compareTo(second) == 0;
    }

    private UserProfileResponse toResponse(UserProfile profile, List<StyleTagResponse> styleTags,
                                           @Nullable Boolean feedCleared) {
        return new UserProfileResponse(
                profile.getDisplayName(),
                profile.getBirthDate(),
                profile.getSex(),
                profile.getHeightCm(),
                profile.getWeightKg(),
                profile.getFootLengthCm(),
                profile.getAverageBudgetPerOutfit(),
                profile.getCurrency(),
                styleTags,
                profile.isMatchCurrentSeason(),
                feedCleared
        );
    }


}
