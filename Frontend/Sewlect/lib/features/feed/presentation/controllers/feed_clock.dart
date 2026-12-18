import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'feed_clock.g.dart';

/// The time as the feed reads it, so a test can move it.
@Riverpod(keepAlive: true)
DateTime Function() feedClock(Ref ref) => DateTime.now;
