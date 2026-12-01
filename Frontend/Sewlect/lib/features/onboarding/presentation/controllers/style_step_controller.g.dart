// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'style_step_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(StyleStepController)
final styleStepControllerProvider = StyleStepControllerProvider._();

final class StyleStepControllerProvider
    extends $AsyncNotifierProvider<StyleStepController, StyleStepState> {
  StyleStepControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'styleStepControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$styleStepControllerHash();

  @$internal
  @override
  StyleStepController create() => StyleStepController();
}

String _$styleStepControllerHash() =>
    r'8d72c0e66cc0f7f170b8090b451fe2cb5744bf5c';

abstract class _$StyleStepController extends $AsyncNotifier<StyleStepState> {
  FutureOr<StyleStepState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<StyleStepState>, StyleStepState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<StyleStepState>, StyleStepState>,
              AsyncValue<StyleStepState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
