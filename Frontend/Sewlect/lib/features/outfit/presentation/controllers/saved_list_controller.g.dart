// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_list_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SavedListController)
final savedListControllerProvider = SavedListControllerFamily._();

final class SavedListControllerProvider
    extends $AsyncNotifierProvider<SavedListController, SavedListState> {
  SavedListControllerProvider._({
    required SavedListControllerFamily super.from,
    required SavedSegment super.argument,
  }) : super(
         retry: noAutomaticRetry,
         name: r'savedListControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$savedListControllerHash();

  @override
  String toString() {
    return r'savedListControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SavedListController create() => SavedListController();

  @override
  bool operator ==(Object other) {
    return other is SavedListControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$savedListControllerHash() =>
    r'3977727ca3893bc7724632673571ffbbd46191bb';

final class SavedListControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          SavedListController,
          AsyncValue<SavedListState>,
          SavedListState,
          FutureOr<SavedListState>,
          SavedSegment
        > {
  SavedListControllerFamily._()
    : super(
        retry: noAutomaticRetry,
        name: r'savedListControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SavedListControllerProvider call(SavedSegment segment) =>
      SavedListControllerProvider._(argument: segment, from: this);

  @override
  String toString() => r'savedListControllerProvider';
}

abstract class _$SavedListController extends $AsyncNotifier<SavedListState> {
  late final _$args = ref.$arg as SavedSegment;
  SavedSegment get segment => _$args;

  FutureOr<SavedListState> build(SavedSegment segment);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<SavedListState>, SavedListState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<SavedListState>, SavedListState>,
              AsyncValue<SavedListState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
