// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outfit_sharer_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(outfitSharer)
final outfitSharerProvider = OutfitSharerProvider._();

final class OutfitSharerProvider
    extends $FunctionalProvider<OutfitSharer, OutfitSharer, OutfitSharer>
    with $Provider<OutfitSharer> {
  OutfitSharerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'outfitSharerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$outfitSharerHash();

  @$internal
  @override
  $ProviderElement<OutfitSharer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OutfitSharer create(Ref ref) {
    return outfitSharer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OutfitSharer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OutfitSharer>(value),
    );
  }
}

String _$outfitSharerHash() => r'9640a13f976b9cdee762aa6c121936538a283c6b';
