// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'avatar_editor.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Changes the profile picture. The state is true while a picture is being
/// uploaded or removed.

@ProviderFor(AvatarEditor)
final avatarEditorProvider = AvatarEditorProvider._();

/// Changes the profile picture. The state is true while a picture is being
/// uploaded or removed.
final class AvatarEditorProvider extends $NotifierProvider<AvatarEditor, bool> {
  /// Changes the profile picture. The state is true while a picture is being
  /// uploaded or removed.
  AvatarEditorProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'avatarEditorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$avatarEditorHash();

  @$internal
  @override
  AvatarEditor create() => AvatarEditor();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$avatarEditorHash() => r'c332eaed35f49f0e2f33bb55df6cb7e1afe956f6';

/// Changes the profile picture. The state is true while a picture is being
/// uploaded or removed.

abstract class _$AvatarEditor extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
