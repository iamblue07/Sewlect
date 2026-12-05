import 'package:sewlect/core/polling/poll_cadence.dart';

abstract final class TryonTuning {
  static const PollCadence cadence = PollCadence.tryOn;
  static const failuresBeforeError = 3;
  static const historyStripCount = 10;
  static const historyLookupPages = 3;
  static const historyLoadMoreLookahead = 6;
}
