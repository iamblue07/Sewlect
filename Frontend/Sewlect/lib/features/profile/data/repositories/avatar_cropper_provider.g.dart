// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'avatar_cropper_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(avatarCropper)
final avatarCropperProvider = AvatarCropperProvider._();

final class AvatarCropperProvider
    extends $FunctionalProvider<AvatarCropper, AvatarCropper, AvatarCropper>
    with $Provider<AvatarCropper> {
  AvatarCropperProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'avatarCropperProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$avatarCropperHash();

  @$internal
  @override
  $ProviderElement<AvatarCropper> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AvatarCropper create(Ref ref) {
    return avatarCropper(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AvatarCropper value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AvatarCropper>(value),
    );
  }
}

String _$avatarCropperHash() => r'6be11c75196376b65c6d0ff95c207764e2de50c2';
