import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';

part 'app_version.g.dart';

/// The version and build number from `pubspec.yaml`, like "1.1.0 (23)", so
/// what Settings shows is the build the person is running.
@Riverpod(keepAlive: true, retry: noAutomaticRetry)
Future<String> appVersion(Ref ref) async {
  final info = await PackageInfo.fromPlatform();
  return info.buildNumber.isEmpty
      ? info.version
      : '${info.version} (${info.buildNumber})';
}
