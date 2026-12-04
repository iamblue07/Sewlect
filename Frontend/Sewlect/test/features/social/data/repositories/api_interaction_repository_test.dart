import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/social/data/repositories/api_interaction_repository.dart';
import 'package:sewlect/features/social/social.dart';
import 'package:sewlect_api/sewlect_api.dart';

import '../../../../helpers/fake_http_adapter.dart';

void main() {
  const stateBody = {
    'active': true,
    'engagement': {
      'likeCount': 13,
      'likedByViewer': true,
      'savedByViewer': false,
    },
  };

  late FakeHttpAdapter adapter;
  late ApiInteractionRepository repository;

  setUp(() {
    adapter = FakeHttpAdapter(
      (_) async => FakeHttpAdapter.json(200, stateBody),
    );
    final api = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    repository = ApiInteractionRepository(
      interactions: SocialInteractionsClient(api),
    );
  });

  void expectCall(String method, String path) {
    final request = adapter.requests.single;
    expect(request.method, method);
    expect(request.path, path);
  }

  test('liking posts to like and returns the server engagement', () async {
    final engagement = await repository.setLiked('o1', liked: true);

    expectCall('POST', '/api/v1/outfits/o1/like');
    expect(
      engagement,
      const Engagement(
        likeCount: 13,
        likedByViewer: true,
        savedByViewer: false,
      ),
    );
  });

  test('unliking calls unlike', () async {
    await repository.setLiked('o1', liked: false);

    expectCall('DELETE', '/api/v1/outfits/o1/like');
  });

  test('saving posts to save', () async {
    await repository.setSaved('o1', saved: true);

    expectCall('POST', '/api/v1/outfits/o1/save');
  });

  test('unsaving calls unsave', () async {
    await repository.setSaved('o1', saved: false);

    expectCall('DELETE', '/api/v1/outfits/o1/save');
  });

  test('failures map to AppFailure', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(429);

    await expectLater(
      repository.setLiked('o1', liked: true),
      throwsA(isA<RateLimitedFailure>()),
    );
    expect(adapter.requests, hasLength(1));
  });

  test('a failed call is never retried', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(502);

    await expectLater(
      repository.setSaved('o1', saved: true),
      throwsA(isA<UpstreamFailure>()),
    );
    expect(adapter.requests, hasLength(1));
  });
}
