import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/profile/domain/models/user_profile.dart';

part 'profile_update.freezed.dart';

/// What the server answered to a change of the profile or of the season
/// setting.
@freezed
abstract class ProfileUpdate with _$ProfileUpdate {
  const factory({
    required UserProfile profile,

    /// Whether the person's unseen feed was thrown away. False when the reset
    /// budget was spent: the change is saved and the feed stays as it is.
    required bool feedCleared,
  }) = _ProfileUpdate;
}
