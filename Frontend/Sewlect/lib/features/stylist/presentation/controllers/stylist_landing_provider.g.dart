// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stylist_landing_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(stylistLanding)
final stylistLandingProvider = StylistLandingProvider._();

final class StylistLandingProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  StylistLandingProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'stylistLandingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stylistLandingHash();

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    return stylistLanding(ref);
  }
}

String _$stylistLandingHash() => r'd65f9de98e907323689c3c27ad90c6f3ba0c211c';
