// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stylist_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(stylistRepository)
final stylistRepositoryProvider = StylistRepositoryProvider._();

final class StylistRepositoryProvider
    extends
        $FunctionalProvider<
          StylistRepository,
          StylistRepository,
          StylistRepository
        >
    with $Provider<StylistRepository> {
  StylistRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'stylistRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stylistRepositoryHash();

  @$internal
  @override
  $ProviderElement<StylistRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  StylistRepository create(Ref ref) {
    return stylistRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StylistRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StylistRepository>(value),
    );
  }
}

String _$stylistRepositoryHash() => r'3fe0c2f3064d84217a3fd60e014958d1cd443202';
