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

String _$seasonPreferenceHash() => r'1e61ce28a51711490e67b91ffe840cf0b494f5e0';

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

/// Counts the times a change of the season setting threw the unseen feed
/// away. The feed watches it and starts again from the top.

@ProviderFor(SeasonFeedClears)
final seasonFeedClearsProvider = SeasonFeedClearsProvider._();

/// Counts the times a change of the season setting threw the unseen feed
/// away. The feed watches it and starts again from the top.
final class SeasonFeedClearsProvider
    extends $NotifierProvider<SeasonFeedClears, int> {
  /// Counts the times a change of the season setting threw the unseen feed
  /// away. The feed watches it and starts again from the top.
  SeasonFeedClearsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'seasonFeedClearsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$seasonFeedClearsHash();

  @$internal
  @override
  SeasonFeedClears create() => SeasonFeedClears();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$seasonFeedClearsHash() => r'77b0fdceb550fef056275da69b50ffa28468f142';

/// Counts the times a change of the season setting threw the unseen feed
/// away. The feed watches it and starts again from the top.

abstract class _$SeasonFeedClears extends $Notifier<int> {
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
