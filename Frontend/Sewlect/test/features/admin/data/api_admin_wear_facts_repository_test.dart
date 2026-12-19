import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/admin/data/repositories/api_admin_wear_facts_repository.dart';
import 'package:sewlect/features/admin/domain/enums/wear_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/wear_source.dart';
import 'package:sewlect_api/sewlect_api.dart';

import '../../../helpers/fake_http_adapter.dart';

void main() {
  const body = {
    'productId': 'p1',
    'name': 'Navy shirt',
    'articleType': 'Shirts',
    'garmentRole': 'TOP',
    'profiledAt': '2026-12-18T10:00:00Z',
    'facts': [
      {
        'attribute': 'WARMTH',
        'value': 'LIGHT',
        'source': 'RULE',
        'options': ['LIGHT', 'MEDIUM', 'HEAVY'],
      },
      {
        'attribute': 'FORMALITY_LEVEL',
        'value': 'SMART',
        'source': 'JUDGE',
        'confidence': 0.87,
        'options': ['CASUAL', 'SMART', 'FORMAL'],
      },
      {
        'attribute': 'GARMENT_LENGTH',
        'options': ['SHORT', 'LONG'],
      },
      {
        'attribute': 'SOMETHING_NEW',
        'value': 'X',
        'source': 'JUDGE',
        'options': ['X'],
      },
    ],
  };

  late FakeHttpAdapter adapter;
  late ApiAdminWearFactsRepository repository;

  setUp(() {
    adapter = FakeHttpAdapter((_) async => FakeHttpAdapter.json(200, body));
    final api = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    repository = ApiAdminWearFactsRepository(client: AdminWearFactsClient(api));
  });

  test('reads the profile of a product', () async {
    final profile = await repository.get('p1');

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/api/v1/admin/catalog/products/p1/wear-profile');
    expect(profile.productId, 'p1');
    expect(profile.name, 'Navy shirt');
    expect(profile.garmentRole, 'TOP');
    expect(profile.profiledAt, DateTime.utc(2026, 12, 18, 10));
  });

  test('keeps each fact with its source, confidence and options', () async {
    final profile = await repository.get('p1');

    final warmth = profile.facts.first;
    expect(warmth.attribute, WearAttribute.warmth);
    expect(warmth.value, 'LIGHT');
    expect(warmth.source, WearSource.rule);
    expect(warmth.confidence, isNull);
    expect(warmth.options, ['LIGHT', 'MEDIUM', 'HEAVY']);
    final formality = profile.facts[1];
    expect(formality.source, WearSource.judge);
    expect(formality.confidence, 0.87);
  });

  test('a fact without a value stays, and one this app does not know '
      'is left out', () async {
    final profile = await repository.get('p1');

    expect(profile.facts.map((fact) => fact.attribute), [
      WearAttribute.warmth,
      WearAttribute.formalityLevel,
      WearAttribute.garmentLength,
    ]);
    expect(profile.facts.last.value, isNull);
    expect(profile.facts.last.source, isNull);
  });

  test('saving sends only the facts given, by wire name', () async {
    await repository.set('p1', {
      WearAttribute.warmth: 'HEAVY',
      WearAttribute.layerType: 'COAT',
    });

    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/api/v1/admin/catalog/products/p1/wear-profile');
    expect(jsonDecode(request.data as String), {
      'facts': {'WARMTH': 'HEAVY', 'LAYER_TYPE': 'COAT'},
    });
  });

  test('a value the piece does not allow is a validation failure', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(
      400,
      message: 'COAT is not a layer type for a TOP',
    );

    await expectLater(
      repository.set('p1', {WearAttribute.layerType: 'COAT'}),
      throwsA(
        isA<ValidationFailure>().having(
          (failure) => failure.message,
          'message',
          'COAT is not a layer type for a TOP',
        ),
      ),
    );
    expect(adapter.requests, hasLength(1));
  });

  test('a missing product is not found', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(404);

    await expectLater(
      repository.get('nope'),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}
