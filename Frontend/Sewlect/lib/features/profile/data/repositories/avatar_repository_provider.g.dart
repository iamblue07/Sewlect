// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'avatar_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(avatarRepository)
final avatarRepositoryProvider = AvatarRepositoryProvider._();

final class AvatarRepositoryProvider
    extends
        $FunctionalProvider<
          AvatarRepository,
          AvatarRepository,
          AvatarRepository
        >
    with $Provider<AvatarRepository> {
  AvatarRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'avatarRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$avatarRepositoryHash();

  @$internal
  @override
  $ProviderElement<AvatarRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AvatarRepository create(Ref ref) {
    return avatarRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AvatarRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AvatarRepository>(value),
    );
  }
}

String _$avatarRepositoryHash() => r'f2a752424ccfb07f146df8a338f3b7c5a421b3ca';
