// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_clock.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The time as the feed reads it, so a test can move it.

@ProviderFor(feedClock)
final feedClockProvider = FeedClockProvider._();

/// The time as the feed reads it, so a test can move it.

final class FeedClockProvider
    extends
        $FunctionalProvider<
          DateTime Function(),
          DateTime Function(),
          DateTime Function()
        >
    with $Provider<DateTime Function()> {
  /// The time as the feed reads it, so a test can move it.
  FeedClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedClockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedClockHash();

  @$internal
  @override
  $ProviderElement<DateTime Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DateTime Function() create(Ref ref) {
    return feedClock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime Function()>(value),
    );
  }
}

String _$feedClockHash() => r'0e04af27ccde0d2109e605c04479d1c0d0cd1ef5';
