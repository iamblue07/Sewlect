// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_step_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ProfileStepController)
final profileStepControllerProvider = ProfileStepControllerProvider._();

final class ProfileStepControllerProvider
    extends $AsyncNotifierProvider<ProfileStepController, ProfileStepState> {
  ProfileStepControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'profileStepControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileStepControllerHash();

  @$internal
  @override
  ProfileStepController create() => ProfileStepController();
}

String _$profileStepControllerHash() =>
    r'bce8b136361e11599656bd55b432e790de3619f7';

abstract class _$ProfileStepController
    extends $AsyncNotifier<ProfileStepState> {
  FutureOr<ProfileStepState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<ProfileStepState>, ProfileStepState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ProfileStepState>, ProfileStepState>,
              AsyncValue<ProfileStepState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
