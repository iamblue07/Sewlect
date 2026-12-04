// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outfit_look_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(outfitLook)
final outfitLookProvider = OutfitLookFamily._();

final class OutfitLookProvider
    extends $FunctionalProvider<OutfitLook, OutfitLook, OutfitLook>
    with $Provider<OutfitLook> {
  OutfitLookProvider._({
    required OutfitLookFamily super.from,
    required LookPieces super.argument,
  }) : super(
         retry: null,
         name: r'outfitLookProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$outfitLookHash();

  @override
  String toString() {
    return r'outfitLookProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<OutfitLook> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OutfitLook create(Ref ref) {
    final argument = this.argument as LookPieces;
    return outfitLook(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OutfitLook value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OutfitLook>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is OutfitLookProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$outfitLookHash() => r'01ec28ff196e38e952abe3dca5c5a8bef1fc56e3';

final class OutfitLookFamily extends $Family
    with $FunctionalFamilyOverride<OutfitLook, LookPieces> {
  OutfitLookFamily._()
    : super(
        retry: null,
        name: r'outfitLookProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  OutfitLookProvider call(LookPieces pieces) =>
      OutfitLookProvider._(argument: pieces, from: this);

  @override
  String toString() => r'outfitLookProvider';
}
