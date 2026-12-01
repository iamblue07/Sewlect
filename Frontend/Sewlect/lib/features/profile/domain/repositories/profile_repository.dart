import 'package:sewlect/features/profile/domain/models/profile_changes.dart';
import 'package:sewlect/features/profile/domain/models/style_tag.dart';
import 'package:sewlect/features/profile/domain/models/user_profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile> getProfile();

  Future<UserProfile> updateProfile(ProfileChanges changes);

  Future<List<StyleTag>> replaceStylePreferences(List<String> tagIds);

  Future<List<StyleTag>> getStyleTags();
}
