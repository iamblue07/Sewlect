import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';

part 'app_version.g.dart';

@Riverpod(keepAlive: true, retry: noAutomaticRetry)
Future<String> appVersion(Ref ref) async =>
    (await PackageInfo.fromPlatform()).version;
