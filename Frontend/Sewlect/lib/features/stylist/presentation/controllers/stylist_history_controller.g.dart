// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stylist_history_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(StylistHistoryController)
final stylistHistoryControllerProvider = StylistHistoryControllerProvider._();

final class StylistHistoryControllerProvider
    extends
        $AsyncNotifierProvider<
          StylistHistoryController,
          PagedListState<ConversationSummary>
        > {
  StylistHistoryControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'stylistHistoryControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stylistHistoryControllerHash();

  @$internal
  @override
  StylistHistoryController create() => StylistHistoryController();
}

String _$stylistHistoryControllerHash() =>
    r'ae14fe25513422079fa8f2161b72ece8e95361e0';

abstract class _$StylistHistoryController
    extends $AsyncNotifier<PagedListState<ConversationSummary>> {
  FutureOr<PagedListState<ConversationSummary>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<PagedListState<ConversationSummary>>,
              PagedListState<ConversationSummary>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<PagedListState<ConversationSummary>>,
                PagedListState<ConversationSummary>
              >,
              AsyncValue<PagedListState<ConversationSummary>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
