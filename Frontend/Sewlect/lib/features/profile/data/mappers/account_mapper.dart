import 'package:sewlect/features/profile/data/mappers/avatar_mapper.dart';
import 'package:sewlect/features/profile/domain/enums/account_role.dart';
import 'package:sewlect/features/profile/domain/models/account.dart';
import 'package:sewlect/features/profile/domain/models/onboarding_state.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension AccountMapper on api.AccountResponse {
  Account toDomain() => Account(
    id: id,
    email: email,
    role: _role(role),
    displayName: displayName,
    avatar: avatar?.toDomain(),
    createdAt: createdAt.toUtc(),
    onboarding: OnboardingState(
      profileComplete: onboarding.profileComplete,
      stylesChosen: onboarding.stylesChosen,
      frontPhotoUploaded: onboarding.frontPhotoUploaded,
    ),
  );

  static AccountRole _role(api.AccountResponseRole role) => switch (role) {
    api.AccountResponseRoleKnown(value: api.AccountResponseRoleValue.admin) =>
      AccountRole.admin,
    api.AccountResponseRoleKnown(
      value: api.AccountResponseRoleValue.premium,
    ) => AccountRole.premium,
    api.AccountResponseRoleKnown() ||
    api.AccountResponseRoleUnknown() => AccountRole.user,
  };
}
