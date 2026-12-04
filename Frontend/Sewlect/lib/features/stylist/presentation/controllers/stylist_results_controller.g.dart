// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stylist_results_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(StylistResultsController)
final stylistResultsControllerProvider = StylistResultsControllerFamily._();

final class StylistResultsControllerProvider
    extends
        $AsyncNotifierProvider<StylistResultsController, StylistResultsState> {
  StylistResultsControllerProvider._({
    required StylistResultsControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: noAutomaticRetry,
         name: r'stylistResultsControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$stylistResultsControllerHash();

  @override
  String toString() {
    return r'stylistResultsControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  StylistResultsController create() => StylistResultsController();

  @override
  bool operator ==(Object other) {
    return other is StylistResultsControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$stylistResultsControllerHash() =>
    r'f0c0976675e4d060c6cfa8674c1f404f1702ff9e';

final class StylistResultsControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          StylistResultsController,
          AsyncValue<StylistResultsState>,
          StylistResultsState,
          FutureOr<StylistResultsState>,
          String
        > {
  StylistResultsControllerFamily._()
    : super(
        retry: noAutomaticRetry,
        name: r'stylistResultsControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  StylistResultsControllerProvider call(String conversationId) =>
      StylistResultsControllerProvider._(argument: conversationId, from: this);

  @override
  String toString() => r'stylistResultsControllerProvider';
}

abstract class _$StylistResultsController
    extends $AsyncNotifier<StylistResultsState> {
  late final _$args = ref.$arg as String;
  String get conversationId => _$args;

  FutureOr<StylistResultsState> build(String conversationId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<StylistResultsState>, StylistResultsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<StylistResultsState>, StylistResultsState>,
              AsyncValue<StylistResultsState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
