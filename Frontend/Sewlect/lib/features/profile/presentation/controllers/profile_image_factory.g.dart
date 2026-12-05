// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_image_factory.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(profileImageFactory)
final profileImageFactoryProvider = ProfileImageFactoryProvider._();

final class ProfileImageFactoryProvider
    extends
        $FunctionalProvider<
          ProfileImageFactory,
          ProfileImageFactory,
          ProfileImageFactory
        >
    with $Provider<ProfileImageFactory> {
  ProfileImageFactoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileImageFactoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileImageFactoryHash();

  @$internal
  @override
  $ProviderElement<ProfileImageFactory> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ProfileImageFactory create(Ref ref) {
    return profileImageFactory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProfileImageFactory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProfileImageFactory>(value),
    );
  }
}

String _$profileImageFactoryHash() =>
    r'30ee7ae3725764889e895193d7879eb0dd73ca64';
