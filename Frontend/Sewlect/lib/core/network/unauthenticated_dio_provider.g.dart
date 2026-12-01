// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unauthenticated_dio_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(unauthenticatedDio)
final unauthenticatedDioProvider = UnauthenticatedDioProvider._();

final class UnauthenticatedDioProvider
    extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  UnauthenticatedDioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unauthenticatedDioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unauthenticatedDioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return unauthenticatedDio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$unauthenticatedDioHash() =>
    r'951dd23f227d56efedd837db1bbab5ddcbceaf07';
