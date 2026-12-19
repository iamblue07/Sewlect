import 'dart:typed_data';

import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/profile/profile.dart';

final List<StyleTag> testStyleTags = [
  for (final name in [
    'minimalist',
    'streetwear',
    'preppy',
    'athleisure',
    'vintage',
    'bohemian',
    'formal',
    'casual',
    'classic',
    'sporty',
    'edgy',
    'romantic',
  ])
    StyleTag(id: 'tag-$name', name: name),
];

final class FakeProfileRepository implements ProfileRepository {
  new({
    this.profile = const UserProfile(styleTags: []),
    this.appliesAllChanges = false,
  });

  UserProfile profile;
  final bool appliesAllChanges;
  final List<Object> calls = [];
  AppFailure? Function(Object call)? failWith;

  /// Whether turning the season setting over clears the unseen feed.
  bool seasonClearsFeed = true;

  void _record(Object call) {
    calls.add(call);
    if (failWith?.call(call) case final failure?) {
      throw failure;
    }
  }

  @override
  Future<UserProfile> getProfile() async {
    _record('getProfile');
    return profile;
  }

  @override
  Future<UserProfile> updateProfile(ProfileChanges changes) async {
    _record(changes);
    if (!appliesAllChanges) {
      return profile = profile.copyWith(sex: changes.sex ?? profile.sex);
    }
    T? next<T>(ClearableProfileField field, T? changed, T? stored) =>
        changes.clear.contains(field) ? null : changed ?? stored;
    return profile = profile.copyWith(
      displayName: changes.displayName ?? profile.displayName,
      birthDate: next(
        ClearableProfileField.birthDate,
        changes.birthDate,
        profile.birthDate,
      ),
      sex: changes.sex ?? profile.sex,
      heightCm: next(
        ClearableProfileField.heightCm,
        changes.heightCm,
        profile.heightCm,
      ),
      weightKg: next(
        ClearableProfileField.weightKg,
        changes.weightKg,
        profile.weightKg,
      ),
      footLengthCm: next(
        ClearableProfileField.footLengthCm,
        changes.footLengthCm,
        profile.footLengthCm,
      ),
      averageBudgetPerOutfit: next(
        ClearableProfileField.averageBudgetPerOutfit,
        changes.averageBudgetPerOutfit,
        profile.averageBudgetPerOutfit,
      ),
      currency: changes.currency ?? profile.currency,
    );
  }

  @override
  Future<SeasonUpdate> setMatchCurrentSeason({required bool value}) async {
    _record(('season', value));
    profile = profile.copyWith(matchCurrentSeason: value);
    return SeasonUpdate(profile: profile, feedCleared: seasonClearsFeed);
  }

  @override
  Future<List<StyleTag>> replaceStylePreferences(List<String> tagIds) async {
    _record(tagIds);
    return [
      for (final tag in testStyleTags)
        if (tagIds.contains(tag.id)) tag,
    ];
  }

  @override
  Future<List<StyleTag>> getStyleTags() async {
    _record('getStyleTags');
    return testStyleTags;
  }
}

final class FakeBodyPhotoRepository implements BodyPhotoRepository {
  final List<(PhotoType, Uint8List)> uploads = [];
  AppFailure? uploadFailure;
  AppFailure? listFailure;
  int listCalls = 0;

  @override
  Future<BodyPhoto> upload(PhotoType type, Uint8List jpegBytes) async {
    uploads.add((type, jpegBytes));
    if (uploadFailure case final failure?) {
      throw failure;
    }
    return BodyPhoto(type: type, downloadUrl: Uri.parse('https://r2.test/p'));
  }

  List<BodyPhoto> stored = const [];

  @override
  Future<List<BodyPhoto>> list() async {
    listCalls++;
    if (listFailure case final failure?) {
      throw failure;
    }
    return stored;
  }
}
