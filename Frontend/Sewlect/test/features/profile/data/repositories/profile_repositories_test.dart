import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/network/storage_dio_factory.dart';
import 'package:sewlect/core/network/storage_uploader.dart';
import 'package:sewlect/features/profile/data/repositories/api_avatar_repository.dart';
import 'package:sewlect/features/profile/data/repositories/api_body_photo_repository.dart';
import 'package:sewlect/features/profile/data/repositories/api_profile_repository.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect_api/sewlect_api.dart';

import '../../../../helpers/fake_http_adapter.dart';

void main() {
  const uploadUrl = 'https://r2.test/bucket/front.jpg?signature=x';
  const profileBody = {
    'styleTags': <Object>[],
    'sex': 'FEMALE',
    'matchCurrentSeason': true,
  };

  late FakeHttpAdapter adapter;
  late Dio api;

  setUp(() {
    adapter = FakeHttpAdapter((_) async => FakeHttpAdapter.json(200, null));
    api = Dio(
      BaseOptions(
        baseUrl: 'http://api.test',
        headers: {'Authorization': 'Bearer access'},
      ),
    )..httpClientAdapter = adapter;
  });

  group('ApiProfileRepository', () {
    late ApiProfileRepository repository;

    setUp(() {
      adapter.handler = (_) async => FakeHttpAdapter.json(200, profileBody);
      repository = ApiProfileRepository(
        profile: ProfileClient(api),
        styleTags: StyleTagsClient(api),
      );
    });

    test('updateProfile sends only the given fields', () async {
      final update = await repository.updateProfile(
        ProfileChanges(
          displayName: 'Daniel',
          birthDate: DateTime.utc(2000, 2, 9),
          heightCm: 182.5,
        ),
      );

      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.path, '/api/v1/users/me/profile');
      expect(jsonDecode(request.data as String), {
        'displayName': 'Daniel',
        'birthDate': '2000-02-09',
        'heightCm': 182.5,
      });
      expect(update.profile.sex, Sex.female);
    });

    test('a saved budget says if the feed was cleared with it', () async {
      adapter.handler = (_) async =>
          FakeHttpAdapter.json(200, {...profileBody, 'feedCleared': true});
      const changes = ProfileChanges(
        averageBudgetPerOutfit: 150,
        currency: 'EUR',
      );

      expect((await repository.updateProfile(changes)).feedCleared, isTrue);

      adapter.handler = (_) async =>
          FakeHttpAdapter.json(200, {...profileBody, 'feedCleared': false});
      expect((await repository.updateProfile(changes)).feedCleared, isFalse);

      adapter.handler = (_) async => FakeHttpAdapter.json(200, profileBody);
      expect((await repository.updateProfile(changes)).feedCleared, isFalse);
    });

    test('the season setting is read from the profile', () async {
      adapter.handler = (_) async => FakeHttpAdapter.json(200, {
        ...profileBody,
        'matchCurrentSeason': false,
      });

      final profile = await repository.getProfile();

      expect(profile.matchCurrentSeason, isFalse);
    });

    test('the season setting goes out alone, and says if the feed was '
        'cleared', () async {
      adapter.handler = (_) async => FakeHttpAdapter.json(200, {
        ...profileBody,
        'matchCurrentSeason': false,
        'feedCleared': true,
      });

      final update = await repository.setMatchCurrentSeason(value: false);

      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.path, '/api/v1/users/me/profile');
      expect(jsonDecode(request.data as String), {'matchCurrentSeason': false});
      expect(update.profile.matchCurrentSeason, isFalse);
      expect(update.feedCleared, isTrue);
    });

    test('a saved season setting that kept the feed says so', () async {
      adapter.handler = (_) async =>
          FakeHttpAdapter.json(200, {...profileBody, 'feedCleared': false});

      final update = await repository.setMatchCurrentSeason(value: true);

      expect(update.feedCleared, isFalse);
    });

    test('an answer that does not mention the feed counts as kept', () async {
      final update = await repository.setMatchCurrentSeason(value: true);

      expect(update.feedCleared, isFalse);
    });

    test('a refused season change is a failure', () async {
      adapter.handler = (_) async => FakeHttpAdapter.errorBody(429);

      await expectLater(
        repository.setMatchCurrentSeason(value: false),
        throwsA(isA<RateLimitedFailure>()),
      );
    });

    for (final field in ClearableProfileField.values) {
      test('clearing ${field.name} names it in clear', () async {
        await repository.updateProfile(ProfileChanges(clear: {field}));

        expect(jsonDecode(adapter.requests.single.data as String), {
          'clear': [field.name],
        });
      });
    }

    test('a budget goes out with its currency', () async {
      await repository.updateProfile(
        const ProfileChanges(averageBudgetPerOutfit: 150, currency: 'EUR'),
      );

      expect(jsonDecode(adapter.requests.single.data as String), {
        'averageBudgetPerOutfit': 150.0,
        'currency': 'EUR',
      });
    });

    test('replaceStylePreferences puts the ids under /users/me', () async {
      adapter.handler = (_) async => FakeHttpAdapter.json(200, [
        {'id': 't1', 'name': 'minimalist'},
      ]);

      final tags = await repository.replaceStylePreferences(['t1']);

      final request = adapter.requests.single;
      expect(request.path, '/api/v1/users/me/style-preferences');
      expect(jsonDecode(request.data as String), {
        'styleTagIds': ['t1'],
      });
      expect(tags, [const StyleTag(id: 't1', name: 'minimalist')]);
    });

    test('a rejected update is a validation failure', () async {
      adapter.handler = (_) async => FakeHttpAdapter.errorBody(
        400,
        fieldErrors: {'birthDate': 'must be a past date'},
      );

      await expectLater(
        repository.updateProfile(const ProfileChanges(displayName: 'D')),
        throwsA(
          isA<ValidationFailure>().having(
            (failure) => failure.fieldErrors,
            'fieldErrors',
            {'birthDate': 'must be a past date'},
          ),
        ),
      );
    });
  });

  group('ApiAvatarRepository', () {
    final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9]);
    late ApiAvatarRepository repository;

    setUp(() {
      adapter.handler = (options) async => switch (options.path) {
        '/api/v1/users/me/avatar/upload-url' => FakeHttpAdapter.json(200, {
          'uploadUrl': uploadUrl,
          'expiresAt': '2026-12-01T10:15:00Z',
        }),
        '/api/v1/users/me/avatar/confirm' => FakeHttpAdapter.json(200, {
          'url': 'https://r2.test/avatar',
          'updatedAt': '2026-12-06T10:00:00Z',
        }),
        '/api/v1/users/me/avatar' => ResponseBody.fromString('', 204),
        _ => ResponseBody.fromString('', 200),
      };
      final storage = StorageDioFactory.create()..httpClientAdapter = adapter;
      repository = ApiAvatarRepository(
        client: ProfilePictureClient(api),
        storage: StorageUploader(storage),
      );
    });

    test('upload requests the URL, puts the bytes, then confirms', () async {
      final avatar = await repository.upload(bytes);

      expect(
        adapter.requests.map((request) => '${request.method} ${request.uri}'),
        [
          'POST http://api.test/api/v1/users/me/avatar/upload-url',
          'PUT $uploadUrl',
          'POST http://api.test/api/v1/users/me/avatar/confirm',
        ],
      );
      expect(avatar.url, Uri.parse('https://r2.test/avatar'));
      expect(avatar.updatedAt, DateTime.utc(2026, 12, 6, 10));
    });

    test('the storage PUT has no Bearer header and a JPEG type', () async {
      await repository.upload(bytes);

      final put = adapter.requests[1];
      expect(
        put.headers.keys.map((key) => key.toLowerCase()),
        isNot(contains('authorization')),
      );
      expect(put.contentType, StorageUploader.jpegContentType);
    });

    test('a rejected storage PUT skips confirm', () async {
      adapter.handler = (options) async => options.method == 'PUT'
          ? ResponseBody.fromString('<Error/>', 403)
          : FakeHttpAdapter.json(200, {
              'uploadUrl': uploadUrl,
              'expiresAt': '2026-12-01T10:15:00Z',
            });

      await expectLater(
        repository.upload(bytes),
        throwsA(isA<ForbiddenFailure>()),
      );
      expect(adapter.requests, hasLength(2));
    });

    test('remove deletes the picture', () async {
      await repository.remove();

      final request = adapter.requests.single;
      expect(request.method, 'DELETE');
      expect(request.path, '/api/v1/users/me/avatar');
    });
  });

  group('ApiBodyPhotoRepository', () {
    final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9]);
    late ApiBodyPhotoRepository repository;

    setUp(() {
      adapter.handler = (options) async => switch (options.path) {
        '/api/v1/users/me/photos/upload-url' => FakeHttpAdapter.json(200, {
          'uploadUrl': uploadUrl,
          'expiresAt': '2026-12-01T10:15:00Z',
        }),
        '/api/v1/users/me/photos/confirm' => FakeHttpAdapter.json(200, {
          'photoType': 'FRONT',
          'downloadUrl': 'https://r2.test/download',
        }),
        _ => ResponseBody.fromString('', 200),
      };
      final storage = StorageDioFactory.create()..httpClientAdapter = adapter;
      repository = ApiBodyPhotoRepository(
        client: BodyPhotosClient(api),
        storage: StorageUploader(storage),
      );
    });

    test('upload requests the URL, puts the bytes, then confirms', () async {
      final photo = await repository.upload(PhotoType.front, bytes);

      expect(
        adapter.requests.map((request) => '${request.method} ${request.uri}'),
        [
          'POST http://api.test/api/v1/users/me/photos/upload-url',
          'PUT $uploadUrl',
          'POST http://api.test/api/v1/users/me/photos/confirm',
        ],
      );
      expect(jsonDecode(adapter.requests.first.data as String), {
        'photoType': 'FRONT',
      });
      expect(photo.type, PhotoType.front);
    });

    test('the storage PUT has no Bearer header and a JPEG type', () async {
      await repository.upload(PhotoType.front, bytes);

      final put = adapter.requests[1];
      expect(
        put.headers.keys.map((key) => key.toLowerCase()),
        isNot(contains('authorization')),
      );
      expect(put.contentType, StorageUploader.jpegContentType);
      expect(put.headers[Headers.contentLengthHeader], bytes.length);
    });

    test('a rejected storage PUT is a failure and skips confirm', () async {
      adapter.handler = (options) async => options.method == 'PUT'
          ? ResponseBody.fromString('<Error/>', 403)
          : FakeHttpAdapter.json(200, {
              'uploadUrl': uploadUrl,
              'expiresAt': '2026-12-01T10:15:00Z',
            });

      await expectLater(
        repository.upload(PhotoType.front, bytes),
        throwsA(isA<ForbiddenFailure>()),
      );
      expect(adapter.requests, hasLength(2));
    });
  });
}
