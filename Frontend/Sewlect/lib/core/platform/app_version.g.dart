// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_version.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The version from `pubspec.yaml`, like "1.9.2", so what Settings shows is
/// the build the person is running. The build number after the `+` is only
/// Android's version code and is not shown.

@ProviderFor(appVersion)
final appVersionProvider = AppVersionProvider._();

/// The version from `pubspec.yaml`, like "1.9.2", so what Settings shows is
/// the build the person is running. The build number after the `+` is only
/// Android's version code and is not shown.

final class AppVersionProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// The version from `pubspec.yaml`, like "1.9.2", so what Settings shows is
  /// the build the person is running. The build number after the `+` is only
  /// Android's version code and is not shown.
  AppVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'appVersionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appVersionHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return appVersion(ref);
  }
}

String _$appVersionHash() => r'9bff860bb443f54896f0ed1ad3e5784c89444071';
