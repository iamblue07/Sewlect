// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'body_photos.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BodyPhotos)
final bodyPhotosProvider = BodyPhotosProvider._();

final class BodyPhotosProvider
    extends $AsyncNotifierProvider<BodyPhotos, BodyPhotosState> {
  BodyPhotosProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'bodyPhotosProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bodyPhotosHash();

  @$internal
  @override
  BodyPhotos create() => BodyPhotos();
}

String _$bodyPhotosHash() => r'7f204b493f88fe0556ca78d41d7f3eb44660a142';

abstract class _$BodyPhotos extends $AsyncNotifier<BodyPhotosState> {
  FutureOr<BodyPhotosState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<BodyPhotosState>, BodyPhotosState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<BodyPhotosState>, BodyPhotosState>,
              AsyncValue<BodyPhotosState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
