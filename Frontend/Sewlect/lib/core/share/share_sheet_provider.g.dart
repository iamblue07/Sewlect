// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'share_sheet_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(shareSheet)
final shareSheetProvider = ShareSheetProvider._();

final class ShareSheetProvider
    extends $FunctionalProvider<ShareSheet, ShareSheet, ShareSheet>
    with $Provider<ShareSheet> {
  ShareSheetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shareSheetProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shareSheetHash();

  @$internal
  @override
  $ProviderElement<ShareSheet> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ShareSheet create(Ref ref) {
    return shareSheet(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShareSheet value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShareSheet>(value),
    );
  }
}

String _$shareSheetHash() => r'de8c06240edc6c4b9fc46f26da9b4ffad4fdaac8';
