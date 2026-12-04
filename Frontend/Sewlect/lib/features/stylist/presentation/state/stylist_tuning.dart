import 'package:sewlect/core/polling/poll_cadence.dart';

abstract final class StylistTuning {
  static const PollCadence cadence = PollCadence.stylistResults;
  static const pageSize = 20;
  static const loadMoreLookahead = 5;
  static const counterFrom = 5;
  static const counterEmphasisFrom = 2;
}
