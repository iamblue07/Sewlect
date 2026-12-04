import 'package:sewlect/core/polling/poll_cadence.dart';

abstract final class TryonTuning {
  static const PollCadence cadence = PollCadence.tryOn;
  static const failuresBeforeError = 3;
}
