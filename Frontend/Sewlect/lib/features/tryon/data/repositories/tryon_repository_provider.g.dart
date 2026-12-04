// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tryon_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(tryonRepository)
final tryonRepositoryProvider = TryonRepositoryProvider._();

final class TryonRepositoryProvider
    extends
        $FunctionalProvider<TryonRepository, TryonRepository, TryonRepository>
    with $Provider<TryonRepository> {
  TryonRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tryonRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tryonRepositoryHash();

  @$internal
  @override
  $ProviderElement<TryonRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TryonRepository create(Ref ref) {
    return tryonRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TryonRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TryonRepository>(value),
    );
  }
}

String _$tryonRepositoryHash() => r'aa40145aea8a163abd9c8b289e8f6a59ed841226';
