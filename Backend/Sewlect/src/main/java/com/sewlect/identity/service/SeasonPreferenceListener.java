package com.sewlect.identity.service;

import java.util.UUID;

public interface SeasonPreferenceListener {

    boolean seasonPreferenceChanged(UUID userId);
}
