import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/outfit/data/repositories/api_saved_outfits_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

import '../../../../helpers/fake_http_adapter.dart';

void main() {
  const outfit = {
    'outfitId': 'o1',
    'compatibilityBreakdown': {
      'colorScore': 0.9,
      'layeringScore': 0.8,
      'structuredScore': 0.7,
      'embeddingScore': 0.6,
      'finalScore': 0.88,
    },
    'totalPrice': 182,
    'items': <Object>[],
    'engagement': {
      'likeCount': 3,
      'likedByViewer': false,
      'savedByViewer': true,
    },
  };

  late FakeHttpAdapter adapter;
  late ApiSavedOutfitsRepository repository;

  Map<String, Object> body({required int page, required int totalPages}) => {
    'items': [outfit],
    'page': page,
    'size': 20,
    'totalElements': 24,
    'totalPages': totalPages,
  };

  setUp(() {
    adapter = FakeHttpAdapter(
      (_) async => FakeHttpAdapter.json(200, body(page: 0, totalPages: 2)),
    );
    final api = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    repository = ApiSavedOutfitsRepository(
      interactions: SocialInteractionsClient(api),
    );
  });

  test('saved maps the outfits, the total and more pages', () async {
    final page = await repository.saved(pageIndex: 0, size: 20);

    final request = adapter.requests.single;
    expect(request.path, '/api/v1/outfits/saved');
    expect(request.queryParameters, {'page': 0, 'size': 20});
    expect(page.outfits.single.outfitId, 'o1');
    expect(page.outfits.single.engagement.savedByViewer, isTrue);
    expect(page.totalCount, 24);
    expect(page.pageIndex, 0);
    expect(page.hasMore, isTrue);
  });

  test('liked calls the liked path and ends on the last page', () async {
    adapter.handler = (_) async =>
        FakeHttpAdapter.json(200, body(page: 1, totalPages: 2));

    final page = await repository.liked(pageIndex: 1, size: 20);

    final request = adapter.requests.single;
    expect(request.path, '/api/v1/outfits/liked');
    expect(request.queryParameters, {'page': 1, 'size': 20});
    expect(page.hasMore, isFalse);
  });

  test('failures map to AppFailure', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(502);

    await expectLater(
      repository.saved(pageIndex: 0, size: 20),
      throwsA(isA<UpstreamFailure>()),
    );
  });
}
