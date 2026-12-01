// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'storage_uploader_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(storageUploader)
final storageUploaderProvider = StorageUploaderProvider._();

final class StorageUploaderProvider
    extends
        $FunctionalProvider<StorageUploader, StorageUploader, StorageUploader>
    with $Provider<StorageUploader> {
  StorageUploaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'storageUploaderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storageUploaderHash();

  @$internal
  @override
  $ProviderElement<StorageUploader> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StorageUploader create(Ref ref) {
    return storageUploader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StorageUploader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StorageUploader>(value),
    );
  }
}

String _$storageUploaderHash() => r'78a61080c6ff20051841c16e9c6124731cce87f8';
