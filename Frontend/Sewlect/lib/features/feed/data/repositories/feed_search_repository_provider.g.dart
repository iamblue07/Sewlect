// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_search_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(feedSearchRepository)
final feedSearchRepositoryProvider = FeedSearchRepositoryProvider._();

final class FeedSearchRepositoryProvider
    extends
        $FunctionalProvider<
          FeedSearchRepository,
          FeedSearchRepository,
          FeedSearchRepository
        >
    with $Provider<FeedSearchRepository> {
  FeedSearchRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedSearchRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedSearchRepositoryHash();

  @$internal
  @override
  $ProviderElement<FeedSearchRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FeedSearchRepository create(Ref ref) {
    return feedSearchRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FeedSearchRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FeedSearchRepository>(value),
    );
  }
}

String _$feedSearchRepositoryHash() =>
    r'3b4ad0f80ce3d8b5444ea97062997afa8decfec6';
