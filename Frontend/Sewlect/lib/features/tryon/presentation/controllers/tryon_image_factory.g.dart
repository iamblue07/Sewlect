// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tryon_image_factory.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(tryonImageFactory)
final tryonImageFactoryProvider = TryonImageFactoryProvider._();

final class TryonImageFactoryProvider
    extends
        $FunctionalProvider<
          TryonImageFactory,
          TryonImageFactory,
          TryonImageFactory
        >
    with $Provider<TryonImageFactory> {
  TryonImageFactoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tryonImageFactoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tryonImageFactoryHash();

  @$internal
  @override
  $ProviderElement<TryonImageFactory> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TryonImageFactory create(Ref ref) {
    return tryonImageFactory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TryonImageFactory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TryonImageFactory>(value),
    );
  }
}

String _$tryonImageFactoryHash() => r'853037eadb205c8e492eb65e10301d75ec250aaf';
