import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/config/app_environment_exception.dart';

part 'app_environment.freezed.dart';

@freezed
abstract class AppEnvironment with _$AppEnvironment {
  const factory({required String name, required Uri apiOrigin}) =
      _AppEnvironment;

  factory fromValues({required String name, required String apiOrigin}) {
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
    return AppEnvironment(name: name, apiOrigin: origin);
  }

  factory fromDartDefines() => AppEnvironment.fromValues(
    name: const String.fromEnvironment(nameKey),
    apiOrigin: const String.fromEnvironment(apiOriginKey),
  );

  const new _();

  static const nameKey = 'SEWLECT_ENVIRONMENT';
  static const apiOriginKey = 'SEWLECT_API_ORIGIN';

  static bool _isOrigin(Uri uri) =>
      (uri.isScheme('http') || uri.isScheme('https')) &&
      uri.host.isNotEmpty &&
      uri.userInfo.isEmpty &&
      uri.path.isEmpty &&
      !uri.hasQuery &&
      !uri.hasFragment;
}
