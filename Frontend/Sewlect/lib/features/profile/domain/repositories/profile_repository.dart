import 'package:sewlect/features/profile/domain/models/profile_changes.dart';
import 'package:sewlect/features/profile/domain/models/profile_update.dart';
import 'package:sewlect/features/profile/domain/models/style_tag.dart';
import 'package:sewlect/features/profile/domain/models/user_profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile> getProfile();

  /// Saves the changes, and says whether the unseen feed was cleared with
  /// them (a new budget does that).
  Future<ProfileUpdate> updateProfile(ProfileChanges changes);

  /// Saves only the season setting, and says whether the unseen feed was
  /// cleared with it.
  Future<ProfileUpdate> setMatchCurrentSeason({required bool value});

  Future<List<StyleTag>> replaceStylePreferences(List<String> tagIds);

  Future<List<StyleTag>> getStyleTags();
}
