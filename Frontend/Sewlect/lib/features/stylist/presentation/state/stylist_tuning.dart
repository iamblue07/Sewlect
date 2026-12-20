import 'package:sewlect/core/polling/poll_cadence.dart';

abstract final class StylistTuning {
  static const PollCadence cadence = PollCadence.stylistResults;
  static const loadMoreLookahead = 5;
  static const counterFrom = 5;
  static const counterEmphasisFrom = 2;

  /// How often the pause countdown counts down.
  static const pauseTick = Duration(seconds: 1);
}
