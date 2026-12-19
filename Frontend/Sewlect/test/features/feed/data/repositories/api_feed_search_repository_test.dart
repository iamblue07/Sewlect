import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/feed/data/repositories/api_feed_search_repository.dart';
import 'package:sewlect/features/feed/domain/enums/relaxed_rule.dart';
import 'package:sewlect_api/sewlect_api.dart';

import '../../../../helpers/fake_http_adapter.dart';

void main() {
  const body = {
    'fallback': true,
    'relaxedRules': <Object>[],
    'outfits': [
      {
        'outfitId': 'outfit-1',
        'compatibilityBreakdown': {
          'colorScore': 0.9,
          'layeringScore': 0.8,
          'structuredScore': 0.7,
          'embeddingScore': 0.6,
          'finalScore': 0.88,
        },
        'totalPrice': 120,
        'items': [
          {
            'itemId': 'item-1',
            'productId': 'p1',
            'productDisplayName': 'Navy shirt',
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
      },
    ],
  };

  late FakeHttpAdapter adapter;
  late ApiFeedSearchRepository repository;

  setUp(() {
    adapter = FakeHttpAdapter((_) async => FakeHttpAdapter.json(200, body));
    final api = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    repository = ApiFeedSearchRepository(client: AiPromptClient(api));
  });

  for (final (forSomeoneElse, matchProfile) in [(false, true), (true, false)]) {
    test('for someone else $forSomeoneElse sends matchProfile', () async {
      await repository.search('linen shirt', forSomeoneElse: forSomeoneElse);

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/api/v1/outfits/prompt');
      expect(
        request.data,
        '{"prompt":"linen shirt","matchProfile":$matchProfile}',
      );
    });
  }

  test('maps the outfits and the fallback flag', () async {
    final result = await repository.search('x', forSomeoneElse: false);

    expect(result.fallback, isTrue);
    expect(result.outfits.single.outfitId, 'outfit-1');
    expect(result.outfits.single.items.single.productName, 'Navy shirt');
    expect(result.outfits.single.engagement.savedByViewer, isTrue);
  });

  test('a search without relaxed rules has none', () async {
    final result = await repository.search('x', forSomeoneElse: false);

    expect(result.relaxedRules, isEmpty);
  });

  test('the relaxed rules are mapped, and one it does not know is left '
      'out', () async {
    adapter.handler = (_) async => FakeHttpAdapter.json(200, {
      ...body,
      'relaxedRules': ['FORMALITY', 'WARMTH', 'SOMETHING_NEW'],
    });

    final result = await repository.search('x', forSomeoneElse: false);

    expect(result.relaxedRules, {RelaxedRule.formality, RelaxedRule.warmth});
  });

  test('a failure maps to AppFailure and is not retried', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(502);

    await expectLater(
      repository.search('x', forSomeoneElse: false),
      throwsA(isA<UpstreamFailure>()),
    );
    expect(adapter.requests, hasLength(1));
  });

  test('a body that cannot be parsed is an unexpected failure', () async {
    adapter.handler = (_) async =>
        FakeHttpAdapter.json(200, {
          'outfits': <Object>[],
          'relaxedRules': <Object>[],
        });

    await expectLater(
      repository.search('x', forSomeoneElse: false),
      throwsA(isA<UnexpectedFailure>()),
    );
  });
}
