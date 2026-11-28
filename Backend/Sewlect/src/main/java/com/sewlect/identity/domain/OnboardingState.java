package com.sewlect.identity.domain;

public record OnboardingState(
        boolean profileComplete,
        boolean stylesChosen,
        boolean frontPhotoUploaded
) {
}
