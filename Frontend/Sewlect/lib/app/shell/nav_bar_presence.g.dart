// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nav_bar_presence.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NavBarPresence)
final navBarPresenceProvider = NavBarPresenceProvider._();

final class NavBarPresenceProvider
    extends $NotifierProvider<NavBarPresence, bool> {
  NavBarPresenceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'navBarPresenceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$navBarPresenceHash();

  @$internal
  @override
  NavBarPresence create() => NavBarPresence();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$navBarPresenceHash() => r'48d399c4dc1bd838cfa4870606926698c4eb4783';

abstract class _$NavBarPresence extends $Notifier<bool> {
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
