// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_version.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The version and build number from `pubspec.yaml`, like "1.1.0 (23)", so
/// what Settings shows is the build the person is running.

@ProviderFor(appVersion)
final appVersionProvider = AppVersionProvider._();

/// The version and build number from `pubspec.yaml`, like "1.1.0 (23)", so
/// what Settings shows is the build the person is running.

final class AppVersionProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// The version and build number from `pubspec.yaml`, like "1.1.0 (23)", so
  /// what Settings shows is the build the person is running.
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

String _$appVersionHash() => r'da07fc762fcda14f7777ccec2dcff09b64293c22';
