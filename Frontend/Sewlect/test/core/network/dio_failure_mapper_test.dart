import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/network/dio_failure_mapper.dart';
import 'package:sewlect/core/network/guard_api_call.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  final options = RequestOptions(path: '/api/v1/test');

  DioException badResponse(
    int status, {
    Object? body,
    String? headerCorrelationId,
  }) => DioException.badResponse(
    statusCode: status,
    requestOptions: options,
    response: Response<Object?>(
      requestOptions: options,
      statusCode: status,
      data: body,
      headers: Headers.fromMap({
        if (headerCorrelationId != null)
          'x-correlation-id': [headerCorrelationId],
      }),
    ),
  );

  Map<String, Object?> errorBody(
    int status, {
    Map<String, String>? fields,
    String? code,
  }) => {
    'timestamp': '2026-11-30T13:16:20.731233119Z',
    'status': status,
    'error': 'Error',
    'message': 'Server message',
    'path': '/api/v1/test',
    'correlationId': 'body-id',
    'fieldErrors': fields,
    'code': ?code,
  };

  group('status codes', () {
    final cases = <int, Matcher>{
      400: isA<ValidationFailure>(),
      401: isA<UnauthenticatedFailure>(),
      403: isA<ForbiddenFailure>(),
      404: isA<NotFoundFailure>(),
      409: isA<ConflictFailure>(),
      422: isA<ContentBlockedFailure>(),
      429: isA<RateLimitedFailure>(),
      502: isA<UpstreamFailure>(),
      503: isA<UnavailableFailure>(),
      500: isA<UnexpectedFailure>(),
      418: isA<UnexpectedFailure>(),
    };
    for (final MapEntry(key: status, value: matcher) in cases.entries) {
      test('$status maps with the body message and correlation id', () {
        final failure = DioFailureMapper.map(
          badResponse(status, body: errorBody(status)),
        );

        expect(failure, matcher);
        expect(failure.correlationId, 'body-id');
        expect(failure.message, 'Server message');
      });
    }
  });

  group('422', () {
    test('with the outfit rule code is a rule violation', () {
      final failure = DioFailureMapper.map(
        badResponse(422, body: errorBody(422, code: 'OUTFIT_RULE_VIOLATION')),
      );

      expect(failure, isA<OutfitRuleViolationFailure>());
      expect(failure.correlationId, 'body-id');
      expect(failure.message, 'Server message');
    });

    test('with another code is still blocked content', () {
      final failure = DioFailureMapper.map(
        badResponse(422, body: errorBody(422, code: 'SOMETHING_ELSE')),
      );

      expect(failure, isA<ContentBlockedFailure>());
    });

    test('without a code is blocked content', () {
      final failure = DioFailureMapper.map(
        badResponse(422, body: errorBody(422)),
      );

      expect(failure, isA<ContentBlockedFailure>());
    });

    test('with a body that is not JSON is blocked content', () {
      final failure = DioFailureMapper.map(
        badResponse(422, body: '<html>nope</html>'),
      );

      expect(failure, isA<ContentBlockedFailure>());
    });

    test('the code does not change other statuses', () {
      final failure = DioFailureMapper.map(
        badResponse(409, body: errorBody(409, code: 'OUTFIT_RULE_VIOLATION')),
      );

      expect(failure, isA<ConflictFailure>());
    });
  });

  test('400 carries the field errors', () {
    final failure = DioFailureMapper.map(
      badResponse(400, body: errorBody(400, fields: {'password': 'too short'})),
    );

    expect(
      failure,
      isA<ValidationFailure>().having((f) => f.fieldErrors, 'fieldErrors', {
        'password': 'too short',
      }),
    );
  });

  test('400 without field errors carries an empty map', () {
    final failure = DioFailureMapper.map(
      badResponse(400, body: errorBody(400)),
    );

    expect((failure as ValidationFailure).fieldErrors, isEmpty);
  });

  test('the body correlation id wins over the header', () {
    final failure = DioFailureMapper.map(
      badResponse(404, body: errorBody(404), headerCorrelationId: 'header-id'),
    );

    expect(failure.correlationId, 'body-id');
  });

  test('the header correlation id is used when the body has none', () {
    final failure = DioFailureMapper.map(
      badResponse(
        502,
        body: '<html>Bad gateway</html>',
        headerCorrelationId: 'header-id',
      ),
    );

    expect(failure, isA<UpstreamFailure>());
    expect(failure.correlationId, 'header-id');
    expect(failure.message, isNull);
  });

  test('an unparseable or mistyped error body keeps the status case', () {
    for (final body in [
      'not json',
      {'status': '404', 'message': 42},
      [1, 2, 3],
      null,
    ]) {
      final failure = DioFailureMapper.map(badResponse(404, body: body));

      expect(failure, isA<NotFoundFailure>(), reason: '$body');
      expect(failure.message, isNull, reason: '$body');
    }
  });

  test('timeouts and connection errors are network failures', () {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.connectionError,
    ]) {
      expect(
        DioFailureMapper.map(DioException(requestOptions: options, type: type)),
        isA<NetworkFailure>(),
        reason: '$type',
      );
    }
  });

  test('a socket exception is a network failure', () {
    expect(
      DioFailureMapper.map(
        DioException(
          requestOptions: options,
          error: const SocketException('Failed host lookup'),
        ),
      ),
      isA<NetworkFailure>(),
    );
  });

  test('an AppFailure carried by the exception is returned as is', () {
    const carried = AppFailure.unauthenticated(correlationId: 'x');

    expect(
      DioFailureMapper.map(
        DioException(requestOptions: options, error: carried),
      ),
      carried,
    );
  });

  test('anything else is unexpected', () {
    for (final type in [
      DioExceptionType.cancel,
      DioExceptionType.badCertificate,
      DioExceptionType.transformTimeout,
      DioExceptionType.unknown,
    ]) {
      expect(
        DioFailureMapper.map(DioException(requestOptions: options, type: type)),
        isA<UnexpectedFailure>(),
        reason: '$type',
      );
    }
  });

  group('through a real Dio', () {
    late FakeHttpAdapter adapter;
    late Dio dio;

    setUp(() {
      adapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.json(200, {'ok': true}),
      );
      dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
        ..httpClientAdapter = adapter;
    });

    test('a success body that is not JSON is unexpected', () async {
      adapter.handler = (_) async => ResponseBody.fromString(
        '{broken',
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

      await expectLater(
        guardApiCall(() => dio.get<Object?>('/api/v1/test')),
        throwsA(isA<UnexpectedFailure>()),
      );
    });

    test('a parse error from the client is unexpected', () async {
      final Object notAMap = <Object?>[];
      for (final parse in <Object? Function()>[
        () => notAMap as Map<String, Object?>,
        () => throw const FormatException('bad body'),
      ]) {
        await expectLater(
          guardApiCall<Object?>(() async => parse()),
          throwsA(isA<UnexpectedFailure>()),
        );
      }
    });

    test('a programming error is not swallowed', () async {
      await expectLater(
        guardApiCall<void>(() async => throw StateError('bug')),
        throwsA(isA<StateError>()),
      );
    });

    test('no connection is a network failure', () async {
      adapter.handler = (_) async =>
          throw const SocketException('Network is unreachable');

      await expectLater(
        guardApiCall(() => dio.get<Object?>('/api/v1/test')),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('an error status carries the header correlation id', () async {
      adapter.handler = (_) async => FakeHttpAdapter.json(
        429,
        {'unexpected': 'shape'},
        headers: {'X-Correlation-Id': 'header-id'},
      );

      await expectLater(
        guardApiCall(() => dio.get<Object?>('/api/v1/test')),
        throwsA(
          isA<RateLimitedFailure>().having(
            (f) => f.correlationId,
            'correlationId',
            'header-id',
          ),
        ),
      );
    });
  });
}
