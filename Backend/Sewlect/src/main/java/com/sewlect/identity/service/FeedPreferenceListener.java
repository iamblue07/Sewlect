package com.sewlect.identity.service;

import com.sewlect.identity.enums.FeedPreferenceChange;

import java.util.UUID;

public interface FeedPreferenceListener {

    boolean feedPreferencesChanged(UUID userId, FeedPreferenceChange change);
}
