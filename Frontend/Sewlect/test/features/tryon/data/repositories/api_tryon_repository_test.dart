import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/tryon/data/repositories/api_tryon_repository.dart';
import 'package:sewlect/features/tryon/tryon.dart';
import 'package:sewlect_api/sewlect_api.dart';

import '../../../../helpers/fake_http_adapter.dart';

void main() {
  const statusBody = {
    'id': 'r1',
    'status': 'PROCESSING',
    'totalSteps': 4,
    'completedSteps': 1,
    'resultImageUrl': null,
    'currentProductId': 'p1',
  };

  late FakeHttpAdapter adapter;
  late ApiTryonRepository repository;

  setUp(() {
    adapter = FakeHttpAdapter(
      (options) async => FakeHttpAdapter.json(
        options.method == 'POST' ? 202 : 200,
        statusBody,
      ),
    );
    final api = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    repository = ApiTryonRepository(client: VirtualTryOnClient(api));
  });

  test('maps a status', () async {
    final status = await repository.status('r1');

    expect(
      status,
      const TryonStatus(
        requestId: 'r1',
        status: TryonRequestStatus.processing,
        totalSteps: 4,
        completedSteps: 1,
        currentProductId: 'p1',
      ),
    );
    expect(status.progress, 0.25);
    expect(status.inFlight, isTrue);
  });

  test('calls each endpoint', () async {
    await repository.status('r1');
    await repository.latest('o1');
    await repository.submit('o1', fresh: false);

    final [status, latest, submit] = adapter.requests;
    expect(status.method, 'GET');
    expect(status.path, '/api/v1/tryon/r1');
    expect(latest.method, 'GET');
    expect(latest.uri.queryParameters, {'outfitId': 'o1'});
    expect(submit.method, 'POST');
    expect(submit.path, '/api/v1/tryon');
  });

  test('an unavailable quota is a failure', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(503);

    await expectLater(repository.quota(), throwsA(isA<UnavailableFailure>()));
  });

  test('no earlier try-on is null', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(404);

    expect(await repository.latest('o1'), isNull);
  });

  test('other latest failures surface', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(502);

    await expectLater(repository.latest('o1'), throwsA(isA<UpstreamFailure>()));
  });

  test('submit sends fresh only for a redo', () async {
    await repository.submit('o1', fresh: false);
    await repository.submit('o1', fresh: true);

    final bodies = [for (final request in adapter.requests) '${request.data}'];
    expect(bodies.first, isNot(contains('fresh: true')));
    expect(bodies.last, contains('true'));
    expect(adapter.requests, hasLength(2));
  });

  test('a refused submit is not retried', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(429);

    await expectLater(
      repository.submit('o1', fresh: false),
      throwsA(isA<RateLimitedFailure>()),
    );
    expect(adapter.requests, hasLength(1));
  });

  test('maps the quota', () async {
    adapter.handler = (_) async => FakeHttpAdapter.json(200, {
      'limit': 5,
      'remaining': 0,
      'resetsAt': '2026-12-02T13:00:00Z',
    });

    final quota = await repository.quota();

    expect(quota.exhausted, isTrue);
    expect(quota.resetsAt, DateTime.utc(2026, 12, 2, 13));
  });
}
