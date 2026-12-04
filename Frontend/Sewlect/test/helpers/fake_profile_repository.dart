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
  new({this.profile = const UserProfile(styleTags: [])});

  UserProfile profile;
  final List<Object> calls = [];
  AppFailure? Function(Object call)? failWith;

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
    return profile = profile.copyWith(sex: changes.sex ?? profile.sex);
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

  @override
  Future<BodyPhoto> upload(PhotoType type, Uint8List jpegBytes) async {
    uploads.add((type, jpegBytes));
    return BodyPhoto(type: type, downloadUrl: Uri.parse('https://r2.test/p'));
  }

  List<BodyPhoto> stored = const [];

  @override
  Future<List<BodyPhoto>> list() async => stored;
}
