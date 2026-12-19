import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/feed/data/repositories/api_feed_repository.dart';
import 'package:sewlect/features/feed/domain/enums/feed_source.dart' as domain;
import 'package:sewlect_api/sewlect_api.dart';

import '../../../../helpers/fake_http_adapter.dart';

void main() {
  const pageBody = {
    'items': [
      {
        'outfitId': 'outfit-1',
        'compatibilityBreakdown': {
          'colorScore': 0.9,
          'layeringScore': 0.8,
          'structuredScore': 0.7,
          'embeddingScore': 0.6,
          'finalScore': 0.88,
        },
        'rankScore': 1.5,
        'totalPrice': 120,
        'items': [
          {
            'itemId': 'item-1',
            'productId': 'p1',
            'imageUrl': 'https://img.test/p1.jpg',
            'basePrice': 40,
            'slot': 'TOP',
            'removable': false,
            'available': true,
          },
        ],
        'engagement': {
          'likeCount': 3,
          'likedByViewer': false,
          'savedByViewer': true,
        },
        'source': 'NEW_STYLES',
      },
    ],
    'nextCursor': 'cursor-2',
  };

  late FakeHttpAdapter adapter;
  late ApiFeedRepository repository;

  setUp(() {
    adapter = FakeHttpAdapter((_) async => FakeHttpAdapter.json(200, pageBody));
    final api = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    repository = ApiFeedRepository(feed: FeedClient(api));
  });

  test('the first page is requested without a cursor', () async {
    final batch = await repository.page();

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/api/v1/feed');
    expect(request.queryParameters, isEmpty);
    expect(batch.nextCursor, 'cursor-2');
    expect(batch.items.single.outfit.outfitId, 'outfit-1');
    expect(batch.items.single.outfit.engagement.savedByViewer, isTrue);
    expect(batch.items.single.source, domain.FeedSource.newStyles);
  });

  test('a later page sends the cursor', () async {
    await repository.page(cursor: 'cursor-2');

    expect(adapter.requests.single.queryParameters, {'cursor': 'cursor-2'});
  });

  test('the end of the feed has no cursor', () async {
    adapter.handler = (_) async =>
        FakeHttpAdapter.json(200, {'items': <Object>[]});

    final batch = await repository.page(cursor: 'cursor-2');

    expect(batch.items, isEmpty);
    expect(batch.nextCursor, isNull);
  });

  test('failures map to AppFailure with the correlation id', () async {
    adapter.handler = (_) async =>
        FakeHttpAdapter.errorBody(503, correlationId: 'corr-1');

    await expectLater(
      repository.page(),
      throwsA(
        isA<UnavailableFailure>().having(
          (failure) => failure.correlationId,
          'correlationId',
          'corr-1',
        ),
      ),
    );
  });

  test('a lost connection is a network failure', () async {
    adapter.handler = (options) async => throw DioException.connectionError(
      requestOptions: options,
      reason: 'offline',
    );

    await expectLater(repository.page(), throwsA(isA<NetworkFailure>()));
  });
}
