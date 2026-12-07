// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'toast_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ToastController)
final toastControllerProvider = ToastControllerProvider._();

final class ToastControllerProvider
    extends $NotifierProvider<ToastController, List<ToastRequest>> {
  ToastControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'toastControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$toastControllerHash();

  @$internal
  @override
  ToastController create() => ToastController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ToastRequest> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ToastRequest>>(value),
    );
  }
}

String _$toastControllerHash() => r'a2b4a9069d6bdda8bffc0230d7564cdb3b98584d';

abstract class _$ToastController extends $Notifier<List<ToastRequest>> {
  List<ToastRequest> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<ToastRequest>, List<ToastRequest>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<ToastRequest>, List<ToastRequest>>,
              List<ToastRequest>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
