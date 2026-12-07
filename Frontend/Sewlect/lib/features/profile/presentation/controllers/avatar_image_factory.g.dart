// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'avatar_image_factory.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(avatarImageFactory)
final avatarImageFactoryProvider = AvatarImageFactoryProvider._();

final class AvatarImageFactoryProvider
    extends
        $FunctionalProvider<
          AvatarImageFactory,
          AvatarImageFactory,
          AvatarImageFactory
        >
    with $Provider<AvatarImageFactory> {
  AvatarImageFactoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'avatarImageFactoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$avatarImageFactoryHash();

  @$internal
  @override
  $ProviderElement<AvatarImageFactory> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AvatarImageFactory create(Ref ref) {
    return avatarImageFactory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AvatarImageFactory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AvatarImageFactory>(value),
    );
  }
}

String _$avatarImageFactoryHash() =>
    r'c84ee8488c34d37e0fe07aae51eab7b04c2034ae';
