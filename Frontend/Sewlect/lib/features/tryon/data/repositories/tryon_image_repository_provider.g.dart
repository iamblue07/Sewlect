// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tryon_image_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(tryonImageRepository)
final tryonImageRepositoryProvider = TryonImageRepositoryProvider._();

final class TryonImageRepositoryProvider
    extends
        $FunctionalProvider<
          TryonImageRepository,
          TryonImageRepository,
          TryonImageRepository
        >
    with $Provider<TryonImageRepository> {
  TryonImageRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tryonImageRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tryonImageRepositoryHash();

  @$internal
  @override
  $ProviderElement<TryonImageRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TryonImageRepository create(Ref ref) {
    return tryonImageRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TryonImageRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TryonImageRepository>(value),
    );
  }
}

String _$tryonImageRepositoryHash() =>
    r'f19287d3827951ec1d2ce47887bcc27fd22b3f65';
