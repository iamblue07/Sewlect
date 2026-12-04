// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_search_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FeedSearchController)
final feedSearchControllerProvider = FeedSearchControllerProvider._();

final class FeedSearchControllerProvider
    extends $NotifierProvider<FeedSearchController, FeedSearchState> {
  FeedSearchControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedSearchControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedSearchControllerHash();

  @$internal
  @override
  FeedSearchController create() => FeedSearchController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FeedSearchState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FeedSearchState>(value),
    );
  }
}

String _$feedSearchControllerHash() =>
    r'7905de00bfbe99aa5d39617b747051650861e368';

abstract class _$FeedSearchController extends $Notifier<FeedSearchState> {
  FeedSearchState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FeedSearchState, FeedSearchState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FeedSearchState, FeedSearchState>,
              FeedSearchState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
