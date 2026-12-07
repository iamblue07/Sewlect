import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/outfit/data/repositories/api_outfit_repository.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect_api/sewlect_api.dart';

import '../../../../helpers/fake_http_adapter.dart';

void main() {
  const breakdown = {
    'colorScore': 0.9,
    'layeringScore': 0.8,
    'structuredScore': 0.7,
    'embeddingScore': 0.6,
    'finalScore': 0.88,
  };

  Map<String, Object?> itemView(String slot, {String id = 'p1'}) => {
    'itemId': 'item-$id',
    'productId': id,
    'productDisplayName': 'Product $id',
    'imageUrl': 'https://img.test/$id.jpg',
    'basePrice': 40,
    'slot': slot,
    'removable': slot == 'OUTERWEAR',
    'available': true,
  };

  Map<String, Object?> outfitBody(String id) => {
    'outfitId': id,
    'compatibilityBreakdown': breakdown,
    'totalPrice': 120,
    'items': [itemView('TOP')],
    'engagement': {
      'likeCount': 3,
      'likedByViewer': false,
      'savedByViewer': true,
    },
  };

  Map<String, Object?> candidate(String id) => {
    'productId': id,
    'productDisplayName': 'Alt $id',
    'imageUrl': '',
    'basePrice': 25.5,
    'projectedBreakdown': breakdown,
  };

  late FakeHttpAdapter adapter;
  late ApiOutfitRepository repository;

  setUp(() {
    adapter = FakeHttpAdapter(
      (_) async => FakeHttpAdapter.json(200, outfitBody('o1')),
    );
    final api = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    repository = ApiOutfitRepository(
      outfits: OutfitsClient(api),
      editing: OutfitEditingClient(api),
      products: ProductsClient(api),
      prompts: AiPromptClient(api),
    );
  });

  void expectCall(String method, String path) {
    final request = adapter.requests.single;
    expect(request.method, method);
    expect(request.path, path);
  }

  test('getOutfit reads the outfit', () async {
    final outfit = await repository.getOutfit('o1');

    expectCall('GET', '/api/v1/outfits/o1');
    expect(outfit.outfitId, 'o1');
    expect(outfit.items.single.role, GarmentRole.top);
    expect(outfit.engagement.savedByViewer, isTrue);
  });

  test(
    'getRails maps filled and empty slots and drops unknown roles',
    () async {
      adapter.handler = (_) async => FakeHttpAdapter.json(200, {
        'outfitId': 'o1',
        'rails': [
          {
            'role': 'TOP',
            'itemId': 'item-p1',
            'current': itemView('TOP'),
            'removable': false,
            'alternatives': [candidate('a1'), candidate('a2')],
          },
          {
            'role': 'OUTERWEAR',
            'removable': true,
            'alternatives': [candidate('a3')],
          },
          {'role': 'HAT', 'removable': true, 'alternatives': <Object>[]},
        ],
      });

      final rails = await repository.getRails('o1');

      expectCall('GET', '/api/v1/outfits/o1/rails');
      expect(rails.outfitId, 'o1');
      expect(rails.rails.map((rail) => rail.role), [
        GarmentRole.top,
        GarmentRole.outerwear,
      ]);
      final filled = rails.rails.first;
      expect(filled.isEmpty, isFalse);
      expect(filled.itemId, 'item-p1');
      expect(filled.current?.productId, 'p1');
      expect(filled.alternatives.map((alt) => alt.productId), ['a1', 'a2']);
      expect(filled.alternatives.first.basePrice, 25.5);
      expect(filled.alternatives.first.productName, 'Alt a1');
      expect(filled.alternatives.first.imageUrl, isNull);
      final empty = rails.rails.last;
      expect(empty.isEmpty, isTrue);
      expect(empty.itemId, isNull);
      expect(empty.removable, isTrue);
    },
  );

  test('item alternatives use the item path', () async {
    adapter.handler = (_) async => FakeHttpAdapter.json(200, [candidate('a1')]);

    final alternatives = await repository.itemAlternatives('o1', 'i1');

    expectCall('GET', '/api/v1/outfits/o1/items/i1/alternatives');
    expect(alternatives.single.productId, 'a1');
  });

  test('slot alternatives use the wire role', () async {
    adapter.handler = (_) async => FakeHttpAdapter.json(200, <Object>[]);

    await repository.slotAlternatives('o1', GarmentRole.fullBody);

    expectCall('GET', '/api/v1/outfits/o1/slots/FULL_BODY/alternatives');
  });

  test('refine posts the prompt to the item and maps the candidates', () async {
    adapter.handler = (_) async =>
        FakeHttpAdapter.json(200, [candidate('a1'), candidate('a2')]);

    final alternatives = await repository.refine(
      'o1',
      'i1',
      RefinePrompt('  darker  '),
    );

    expectCall('POST', '/api/v1/outfits/o1/items/i1/refine');
    expect(jsonDecode(adapter.requests.single.data as String), {
      'prompt': 'darker',
    });
    expect(alternatives.map((alt) => alt.productId), ['a1', 'a2']);
  });

  test('refineEmptySlot posts the prompt to the slot', () async {
    adapter.handler = (_) async => FakeHttpAdapter.json(200, [candidate('a1')]);

    final alternatives = await repository.refineEmptySlot(
      'o1',
      GarmentRole.outerwear,
      RefinePrompt('a dark outerwear piece'),
    );

    expectCall('POST', '/api/v1/outfits/o1/slots/OUTERWEAR/refine');
    expect(jsonDecode(adapter.requests.single.data as String), {
      'prompt': 'a dark outerwear piece',
    });
    expect(alternatives.single.productId, 'a1');
  });

  test('refineEmptySlot accepts the accessory slot', () async {
    adapter.handler = (_) async => FakeHttpAdapter.json(200, <Object>[]);

    await repository.refineEmptySlot(
      'o1',
      GarmentRole.accessory,
      RefinePrompt('a small accessory piece'),
    );

    expectCall('POST', '/api/v1/outfits/o1/slots/ACCESSORY/refine');
  });

  test('refineEmptySlot for any other role is a programming error', () async {
    for (final role in [
      GarmentRole.top,
      GarmentRole.bottom,
      GarmentRole.fullBody,
      GarmentRole.footwear,
    ]) {
      await expectLater(
        repository.refineEmptySlot('o1', role, RefinePrompt('blue')),
        throwsA(isA<ArgumentError>()),
      );
    }
    expect(adapter.requests, isEmpty);
  });

  test('refine failures map to AppFailure and are never retried', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(429);

    await expectLater(
      repository.refine('o1', 'i1', RefinePrompt('blue')),
      throwsA(isA<RateLimitedFailure>()),
    );
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(502);
    await expectLater(
      repository.refineEmptySlot(
        'o1',
        GarmentRole.outerwear,
        RefinePrompt('blue'),
      ),
      throwsA(isA<UpstreamFailure>()),
    );
    expect(adapter.requests, hasLength(2));
  });

  test('swap posts the product and returns the new outfit', () async {
    adapter.handler = (_) async => FakeHttpAdapter.json(200, outfitBody('o2'));

    final outfit = await repository.swap('o1', 'i1', 'p9');

    expectCall('POST', '/api/v1/outfits/o1/items/i1/swap');
    expect(jsonDecode(adapter.requests.single.data as String), {
      'productId': 'p9',
    });
    expect(outfit.outfitId, 'o2');
  });

  test('remove posts to the item', () async {
    adapter.handler = (_) async => FakeHttpAdapter.json(200, outfitBody('o2'));

    final outfit = await repository.remove('o1', 'i1');

    expectCall('POST', '/api/v1/outfits/o1/items/i1/remove');
    expect(outfit.outfitId, 'o2');
  });

  test('add posts the product to the slot', () async {
    adapter.handler = (_) async => FakeHttpAdapter.json(200, outfitBody('o2'));

    final outfit = await repository.add('o1', GarmentRole.accessory, 'p9');

    expectCall('POST', '/api/v1/outfits/o1/slots/ACCESSORY/add');
    expect(jsonDecode(adapter.requests.single.data as String), {
      'productId': 'p9',
    });
    expect(outfit.outfitId, 'o2');
  });

  test('getProduct maps a detail with nulls', () async {
    adapter.handler = (_) async => FakeHttpAdapter.json(200, {
      'productId': 'p1',
      'productDisplayName': 'Linen shirt',
      'basePrice': 39.9,
      'currency': 'EUR',
      'garmentRole': 'TOP',
      'baseColour': 'Navy',
      'primaryColor': 'Navy',
      'secondaryColor': ' ',
      'materialGuess': 'Linen',
      'description': null,
      'styleTags': [
        {'id': 't1', 'name': 'classic'},
      ],
      'available': true,
    });

    final detail = await repository.getProduct('p1');

    expectCall('GET', '/api/v1/products/p1');
    expect(detail.name, 'Linen shirt');
    expect(detail.basePrice, 39.9);
    expect(detail.role, GarmentRole.top);
    expect(detail.colours, ['Navy']);
    expect(detail.material, 'Linen');
    expect(detail.description, isNull);
    expect(detail.fit, isNull);
    expect(detail.imageUrl, isNull);
    expect(detail.styleTags, ['classic']);
  });

  test('failures map to AppFailure', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(404);

    await expectLater(
      repository.getOutfit('o1'),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('a malformed body is an unexpected failure', () async {
    adapter.handler = (_) async => FakeHttpAdapter.json(200, {'outfitId': 1});

    await expectLater(
      repository.getOutfit('o1'),
      throwsA(isA<UnexpectedFailure>()),
    );
  });

  test('an edit is never retried', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(502);

    await expectLater(
      repository.swap('o1', 'i1', 'p9'),
      throwsA(isA<UpstreamFailure>()),
    );
    expect(adapter.requests, hasLength(1));
  });
}
