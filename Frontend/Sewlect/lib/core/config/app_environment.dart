import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/config/app_environment_exception.dart';

part 'app_environment.freezed.dart';

@freezed
abstract class AppEnvironment with _$AppEnvironment {
  const factory({
    required String name,
    required Uri apiOrigin,
    required Uri shareBaseUrl,
  }) = _AppEnvironment;

  factory fromValues({
    required String name,
    required String apiOrigin,
    required String shareBaseUrl,
  }) {
    if (name.trim().isEmpty) {
      throw const AppEnvironmentException(key: nameKey, problem: 'is missing');
    }
    if (apiOrigin.trim().isEmpty) {
      throw const AppEnvironmentException(
        key: apiOriginKey,
        problem: 'is missing',
      );
    }
    final origin = Uri.tryParse(apiOrigin);
    if (origin == null || !_isOrigin(origin)) {
      throw AppEnvironmentException(
        key: apiOriginKey,
        problem:
            'is malformed ("$apiOrigin"); expected an http(s) origin '
            'without a path, such as http://10.0.2.2:8080',
      );
    }
    if (shareBaseUrl.trim().isEmpty) {
      throw const AppEnvironmentException(
        key: shareBaseUrlKey,
        problem: 'is missing',
      );
    }
    final share = Uri.tryParse(shareBaseUrl.replaceFirst(_trailingSlashes, ''));
    if (share == null || !_isWebAddress(share)) {
      throw AppEnvironmentException(
        key: shareBaseUrlKey,
        problem:
            'is malformed ("$shareBaseUrl"); expected an absolute http(s) '
            'URL, such as https://share.sewlect.test',
      );
    }
    return AppEnvironment(name: name, apiOrigin: origin, shareBaseUrl: share);
  }

  factory fromDartDefines() => AppEnvironment.fromValues(
    name: const String.fromEnvironment(nameKey),
    apiOrigin: const String.fromEnvironment(apiOriginKey),
    shareBaseUrl: const String.fromEnvironment(shareBaseUrlKey),
  );

  const new _();

  static const nameKey = 'SEWLECT_ENVIRONMENT';
  static const apiOriginKey = 'SEWLECT_API_ORIGIN';
  static const shareBaseUrlKey = 'SEWLECT_SHARE_BASE_URL';

  static final _trailingSlashes = RegExp(r'/+$');

  static bool _isWebAddress(Uri uri) =>
      (uri.isScheme('http') || uri.isScheme('https')) &&
      uri.host.isNotEmpty &&
      uri.userInfo.isEmpty &&
      !uri.hasQuery &&
      !uri.hasFragment;

  static bool _isOrigin(Uri uri) => _isWebAddress(uri) && uri.path.isEmpty;
}
