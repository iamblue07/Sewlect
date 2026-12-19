import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/features/profile/data/mappers/profile_mapper.dart';
import 'package:sewlect/features/profile/data/mappers/style_tag_mapper.dart';
import 'package:sewlect/features/profile/domain/models/profile_changes.dart';
import 'package:sewlect/features/profile/domain/models/season_update.dart';
import 'package:sewlect/features/profile/domain/models/style_tag.dart';
import 'package:sewlect/features/profile/domain/models/user_profile.dart';
import 'package:sewlect/features/profile/domain/repositories/profile_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiProfileRepository implements ProfileRepository {
  new({required this._profile, required this._styleTags});

  final ProfileClient _profile;
  final StyleTagsClient _styleTags;

  @override
  Future<UserProfile> getProfile() async =>
      (await guardApiCall(_profile.getProfile)).toDomain();

  @override
  Future<UserProfile> updateProfile(ProfileChanges changes) async =>
      (await guardApiCall(
        () => _profile.updateProfile(body: changes.toRequest()),
      )).toDomain();

  @override
  Future<SeasonUpdate> setMatchCurrentSeason({required bool value}) async =>
      (await guardApiCall(
        () => _profile.updateProfile(
          body: UserProfileUpdateRequest(matchCurrentSeason: value),
        ),
      )).toSeasonUpdate();

  @override
  Future<List<StyleTag>> replaceStylePreferences(List<String> tagIds) async {
    final tags = await guardApiCall(
      () => _profile.updateStylePreferences(
        body: UpdateStylePreferencesRequest(styleTagIds: tagIds),
      ),
    );
    return [for (final tag in tags) tag.toDomain()];
  }

  @override
  Future<List<StyleTag>> getStyleTags() async {
    final tags = await guardApiCall(_styleTags.listAll);
    return [for (final tag in tags) tag.toDomain()];
  }
}
