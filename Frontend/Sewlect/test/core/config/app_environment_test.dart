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

  group('AppEnvironment.fromValues', () {
    test('accepts an http origin', () {
      final environment = AppEnvironment.fromValues(
        name: 'dev',
        apiOrigin: 'http://10.0.2.2:8080',
      );

      expect(environment.name, 'dev');
      expect(environment.apiOrigin, Uri.parse('http://10.0.2.2:8080'));
    });

    test('accepts an https origin', () {
      final environment = AppEnvironment.fromValues(
        name: 'prod',
        apiOrigin: 'https://api.sewlect.com',
      );

      expect(environment.apiOrigin, Uri.parse('https://api.sewlect.com'));
    });

    test('rejects a missing name', () {
      expect(
        () => AppEnvironment.fromValues(
          name: ' ',
          apiOrigin: 'http://10.0.2.2:8080',
        ),
        throwsEnvironmentError(AppEnvironment.nameKey),
      );
    });

    test('rejects a missing API origin', () {
      expect(
        () => AppEnvironment.fromValues(name: 'dev', apiOrigin: ''),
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
          () => AppEnvironment.fromValues(name: 'dev', apiOrigin: malformed),
          throwsEnvironmentError(AppEnvironment.apiOriginKey),
        );
      });
    }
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
