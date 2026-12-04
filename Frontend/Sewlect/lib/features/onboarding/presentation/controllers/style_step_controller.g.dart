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
    r'aff19c31c1a14fa89d8fb36c45806fb64ec449fd';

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
