// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outfit_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(outfitRepository)
final outfitRepositoryProvider = OutfitRepositoryProvider._();

final class OutfitRepositoryProvider
    extends
        $FunctionalProvider<
          OutfitRepository,
          OutfitRepository,
          OutfitRepository
        >
    with $Provider<OutfitRepository> {
  OutfitRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'outfitRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$outfitRepositoryHash();

  @$internal
  @override
  $ProviderElement<OutfitRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OutfitRepository create(Ref ref) {
    return outfitRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OutfitRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OutfitRepository>(value),
    );
  }
}

String _$outfitRepositoryHash() => r'ddf07958092b312429432c022df9458635746397';
