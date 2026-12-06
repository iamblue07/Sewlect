import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/config/app_environment.dart';
import 'package:sewlect/core/config/app_environment_exception.dart';

void main() {
  Matcher throwsEnvironmentError(String key) => throwsA(
    isA<AppEnvironmentException>()
        .having((e) => e.key, 'key', key)
        .having(
          (e) => e.toString(),
          'message',
          allOf(
            contains(key),
            contains('--dart-define-from-file=env/dev.json'),
          ),
        ),
  );

  AppEnvironment build({
    String name = 'dev',
    String apiOrigin = 'http://10.0.2.2:8080',
    String shareBaseUrl = 'https://share.sewlect.test',
  }) => AppEnvironment.fromValues(
    name: name,
    apiOrigin: apiOrigin,
    shareBaseUrl: shareBaseUrl,
  );

  group('AppEnvironment share base URL', () {
    test('rejects a missing value', () {
      expect(
        () => build(shareBaseUrl: ' '),
        throwsEnvironmentError(AppEnvironment.shareBaseUrlKey),
      );
    });

    for (final malformed in [
      'share.sewlect.test',
      'ftp://share.sewlect.test',
      'https://',
      'https://share.sewlect.test?a=1',
      'https://share.sewlect.test#top',
      'https://user:secret@share.sewlect.test',
    ]) {
      test('rejects the malformed value "$malformed"', () {
        expect(
          () => build(shareBaseUrl: malformed),
          throwsEnvironmentError(AppEnvironment.shareBaseUrlKey),
        );
      });
    }

    test('drops trailing slashes', () {
      expect(
        build(shareBaseUrl: 'https://share.sewlect.test//').shareBaseUrl,
        Uri.parse('https://share.sewlect.test'),
      );
      expect(
        build(shareBaseUrl: 'https://sewlect.test/app/').shareBaseUrl,
        Uri.parse('https://sewlect.test/app'),
      );
    });
  });

  group('AppEnvironment.fromValues', () {
    test('accepts an http origin', () {
      final environment = build();

      expect(environment.name, 'dev');
      expect(environment.apiOrigin, Uri.parse('http://10.0.2.2:8080'));
    });

    test('accepts an https origin', () {
      final environment = build(
        name: 'prod',
        apiOrigin: 'https://api.sewlect.com',
      );

      expect(environment.apiOrigin, Uri.parse('https://api.sewlect.com'));
    });

    test('rejects a missing name', () {
      expect(
        () => build(name: ' '),
        throwsEnvironmentError(AppEnvironment.nameKey),
      );
    });

    test('rejects a missing API origin', () {
      expect(
        () => build(apiOrigin: ''),
        throwsEnvironmentError(AppEnvironment.apiOriginKey),
      );
    });

    for (final malformed in [
      'not a url',
      '10.0.2.2:8080',
      'ftp://10.0.2.2:8080',
      'http://',
      'http://10.0.2.2:8080/',
      'http://10.0.2.2:8080/api/v1',
      'http://10.0.2.2:8080?debug=true',
      'http://10.0.2.2:8080#top',
      'http://user:secret@10.0.2.2:8080',
    ]) {
      test('rejects the malformed API origin "$malformed"', () {
        expect(
          () => build(apiOrigin: malformed),
          throwsEnvironmentError(AppEnvironment.apiOriginKey),
        );
      });
    }
  });

  group('env/prod.json', () {
    test('is a valid https environment sharing on the API host', () {
      final values = (jsonDecode(
        File('env/prod.json').readAsStringSync(),
      ) as Map<String, dynamic>).cast<String, String>();

      final environment = AppEnvironment.fromValues(
        name: values[AppEnvironment.nameKey]!,
        apiOrigin: values[AppEnvironment.apiOriginKey]!,
        shareBaseUrl: values[AppEnvironment.shareBaseUrlKey]!,
      );

      expect(environment.name, 'prod');
      expect(environment.apiOrigin.scheme, 'https');
      expect(environment.shareBaseUrl.scheme, 'https');
      expect(environment.shareBaseUrl.host, environment.apiOrigin.host);
    });
  });

  group('AppEnvironment.fromDartDefines', () {
    test('fails fast when no dart-defines are provided', () {
      expect(
        AppEnvironment.fromDartDefines,
        throwsA(isA<AppEnvironmentException>()),
      );
    });
  });
}
