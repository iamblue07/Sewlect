// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_section_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The jobs of one section. Its running ones are followed while the section is
/// on screen; when one ends, only this section reads its history again.

@ProviderFor(AdminSectionController)
final adminSectionControllerProvider = AdminSectionControllerFamily._();

/// The jobs of one section. Its running ones are followed while the section is
/// on screen; when one ends, only this section reads its history again.
final class AdminSectionControllerProvider
    extends $AsyncNotifierProvider<AdminSectionController, AdminSectionState> {
  /// The jobs of one section. Its running ones are followed while the section is
  /// on screen; when one ends, only this section reads its history again.
  AdminSectionControllerProvider._({
    required AdminSectionControllerFamily super.from,
    required AdminSection super.argument,
  }) : super(
         retry: noAutomaticRetry,
         name: r'adminSectionControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$adminSectionControllerHash();

  @override
  String toString() {
    return r'adminSectionControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AdminSectionController create() => AdminSectionController();

  @override
  bool operator ==(Object other) {
    return other is AdminSectionControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$adminSectionControllerHash() =>
    r'c7f886fd0b1468496150c4171c0fdc15abab5440';

/// The jobs of one section. Its running ones are followed while the section is
/// on screen; when one ends, only this section reads its history again.

final class AdminSectionControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          AdminSectionController,
          AsyncValue<AdminSectionState>,
          AdminSectionState,
          FutureOr<AdminSectionState>,
          AdminSection
        > {
  AdminSectionControllerFamily._()
    : super(
        retry: noAutomaticRetry,
        name: r'adminSectionControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The jobs of one section. Its running ones are followed while the section is
  /// on screen; when one ends, only this section reads its history again.

  AdminSectionControllerProvider call(AdminSection section) =>
      AdminSectionControllerProvider._(argument: section, from: this);

  @override
  String toString() => r'adminSectionControllerProvider';
}

/// The jobs of one section. Its running ones are followed while the section is
/// on screen; when one ends, only this section reads its history again.

abstract class _$AdminSectionController
    extends $AsyncNotifier<AdminSectionState> {
  late final _$args = ref.$arg as AdminSection;
  AdminSection get section => _$args;

  FutureOr<AdminSectionState> build(AdminSection section);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<AdminSectionState>, AdminSectionState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AdminSectionState>, AdminSectionState>,
              AsyncValue<AdminSectionState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
