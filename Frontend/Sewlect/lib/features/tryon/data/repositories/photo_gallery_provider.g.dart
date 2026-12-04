// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo_gallery_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(photoGallery)
final photoGalleryProvider = PhotoGalleryProvider._();

final class PhotoGalleryProvider
    extends $FunctionalProvider<PhotoGallery, PhotoGallery, PhotoGallery>
    with $Provider<PhotoGallery> {
  PhotoGalleryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'photoGalleryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$photoGalleryHash();

  @$internal
  @override
  $ProviderElement<PhotoGallery> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PhotoGallery create(Ref ref) {
    return photoGallery(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PhotoGallery value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PhotoGallery>(value),
    );
  }
}

String _$photoGalleryHash() => r'c4f4153b59c34d060713945602809b5cbd6178b6';
