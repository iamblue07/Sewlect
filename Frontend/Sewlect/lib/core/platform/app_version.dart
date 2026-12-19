import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';

part 'app_version.g.dart';

/// The version from `pubspec.yaml`, like "1.9.2", so what Settings shows is
/// the build the person is running. The build number after the `+` is only
/// Android's version code and is not shown.
@Riverpod(keepAlive: true, retry: noAutomaticRetry)
Future<String> appVersion(Ref ref) async {
  final info = await PackageInfo.fromPlatform();
  return info.version;
}
