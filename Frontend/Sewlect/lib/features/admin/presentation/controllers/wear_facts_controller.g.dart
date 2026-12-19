// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wear_facts_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One piece's wear facts in the Fix facts sheet. Nothing is saved until the
/// admin saves, and only the facts that changed are sent.

@ProviderFor(WearFactsController)
final wearFactsControllerProvider = WearFactsControllerFamily._();

/// One piece's wear facts in the Fix facts sheet. Nothing is saved until the
/// admin saves, and only the facts that changed are sent.
final class WearFactsControllerProvider
    extends $AsyncNotifierProvider<WearFactsController, WearFactsState> {
  /// One piece's wear facts in the Fix facts sheet. Nothing is saved until the
  /// admin saves, and only the facts that changed are sent.
  WearFactsControllerProvider._({
    required WearFactsControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: noAutomaticRetry,
         name: r'wearFactsControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$wearFactsControllerHash();

  @override
  String toString() {
    return r'wearFactsControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  WearFactsController create() => WearFactsController();

  @override
  bool operator ==(Object other) {
    return other is WearFactsControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$wearFactsControllerHash() =>
    r'8d4ca669c84b9dc607e9a35e3ea3f2b358089d7f';

/// One piece's wear facts in the Fix facts sheet. Nothing is saved until the
/// admin saves, and only the facts that changed are sent.

final class WearFactsControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          WearFactsController,
          AsyncValue<WearFactsState>,
          WearFactsState,
          FutureOr<WearFactsState>,
          String
        > {
  WearFactsControllerFamily._()
    : super(
        retry: noAutomaticRetry,
        name: r'wearFactsControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One piece's wear facts in the Fix facts sheet. Nothing is saved until the
  /// admin saves, and only the facts that changed are sent.

  WearFactsControllerProvider call(String productId) =>
      WearFactsControllerProvider._(argument: productId, from: this);

  @override
  String toString() => r'wearFactsControllerProvider';
}

/// One piece's wear facts in the Fix facts sheet. Nothing is saved until the
/// admin saves, and only the facts that changed are sent.

abstract class _$WearFactsController extends $AsyncNotifier<WearFactsState> {
  late final _$args = ref.$arg as String;
  String get productId => _$args;

  FutureOr<WearFactsState> build(String productId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<WearFactsState>, WearFactsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<WearFactsState>, WearFactsState>,
              AsyncValue<WearFactsState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
