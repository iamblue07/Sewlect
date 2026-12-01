// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'body_photo_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(bodyPhotoRepository)
final bodyPhotoRepositoryProvider = BodyPhotoRepositoryProvider._();

final class BodyPhotoRepositoryProvider
    extends
        $FunctionalProvider<
          BodyPhotoRepository,
          BodyPhotoRepository,
          BodyPhotoRepository
        >
    with $Provider<BodyPhotoRepository> {
  BodyPhotoRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bodyPhotoRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bodyPhotoRepositoryHash();

  @$internal
  @override
  $ProviderElement<BodyPhotoRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BodyPhotoRepository create(Ref ref) {
    return bodyPhotoRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BodyPhotoRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BodyPhotoRepository>(value),
    );
  }
}

String _$bodyPhotoRepositoryHash() =>
    r'827c7a0eb68862ff9edb138f35af80df7e73e7ae';
