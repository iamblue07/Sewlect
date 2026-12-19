// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'season_preference.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the person's outfits follow the current season, or null while the
/// profile isn't known. It reads the profile, so everywhere that shows it
/// agrees, and it writes it back.

@ProviderFor(SeasonPreference)
final seasonPreferenceProvider = SeasonPreferenceProvider._();

/// Whether the person's outfits follow the current season, or null while the
/// profile isn't known. It reads the profile, so everywhere that shows it
/// agrees, and it writes it back.
final class SeasonPreferenceProvider
    extends $NotifierProvider<SeasonPreference, bool?> {
  /// Whether the person's outfits follow the current season, or null while the
  /// profile isn't known. It reads the profile, so everywhere that shows it
  /// agrees, and it writes it back.
  SeasonPreferenceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'seasonPreferenceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$seasonPreferenceHash();

  @$internal
  @override
  SeasonPreference create() => SeasonPreference();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool?>(value),
    );
  }
}

String _$seasonPreferenceHash() => r'c83260dba27299e0a7be977d0de322c030d7cc3f';

/// Whether the person's outfits follow the current season, or null while the
/// profile isn't known. It reads the profile, so everywhere that shows it
/// agrees, and it writes it back.

abstract class _$SeasonPreference extends $Notifier<bool?> {
  bool? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool?, bool?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool?, bool?>,
              bool?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Counts the times a change of the person's preferences (the season, the
/// budget, the styles) threw the unseen feed away. The feed watches it and
/// starts again from the top.

@ProviderFor(FeedRestarts)
final feedRestartsProvider = FeedRestartsProvider._();

/// Counts the times a change of the person's preferences (the season, the
/// budget, the styles) threw the unseen feed away. The feed watches it and
/// starts again from the top.
final class FeedRestartsProvider extends $NotifierProvider<FeedRestarts, int> {
  /// Counts the times a change of the person's preferences (the season, the
  /// budget, the styles) threw the unseen feed away. The feed watches it and
  /// starts again from the top.
  FeedRestartsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedRestartsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedRestartsHash();

  @$internal
  @override
  FeedRestarts create() => FeedRestarts();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$feedRestartsHash() => r'5a6672f6004c0d8154e118a967d349d7de737747';

/// Counts the times a change of the person's preferences (the season, the
/// budget, the styles) threw the unseen feed away. The feed watches it and
/// starts again from the top.

abstract class _$FeedRestarts extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
