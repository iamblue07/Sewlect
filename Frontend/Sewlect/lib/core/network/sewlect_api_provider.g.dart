// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sewlect_api_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sewlectApi)
final sewlectApiProvider = SewlectApiProvider._();

final class SewlectApiProvider
    extends $FunctionalProvider<SewlectApi, SewlectApi, SewlectApi>
    with $Provider<SewlectApi> {
  SewlectApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sewlectApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sewlectApiHash();

  @$internal
  @override
  $ProviderElement<SewlectApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SewlectApi create(Ref ref) {
    return sewlectApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SewlectApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SewlectApi>(value),
    );
  }
}

String _$sewlectApiHash() => r'73e2e7831657998d97ef93207002c7c3979c7f18';
