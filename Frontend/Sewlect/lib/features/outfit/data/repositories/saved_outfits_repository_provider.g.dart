// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_outfits_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(savedOutfitsRepository)
final savedOutfitsRepositoryProvider = SavedOutfitsRepositoryProvider._();

final class SavedOutfitsRepositoryProvider
    extends
        $FunctionalProvider<
          SavedOutfitsRepository,
          SavedOutfitsRepository,
          SavedOutfitsRepository
        >
    with $Provider<SavedOutfitsRepository> {
  SavedOutfitsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'savedOutfitsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savedOutfitsRepositoryHash();

  @$internal
  @override
  $ProviderElement<SavedOutfitsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SavedOutfitsRepository create(Ref ref) {
    return savedOutfitsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SavedOutfitsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SavedOutfitsRepository>(value),
    );
  }
}

String _$savedOutfitsRepositoryHash() =>
    r'8c367493f967e68007a959582498bb00c5f72903';
