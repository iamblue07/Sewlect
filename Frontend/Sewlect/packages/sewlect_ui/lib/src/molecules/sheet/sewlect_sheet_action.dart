import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptic_feedback.dart';

final class SewlectSheetAction {
  const new({
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.busyLabel,
    this.danger = false,
    this.hapticAction,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final String? busyLabel;
  final bool danger;

  /// What the action does, for the haptic; a plain press when null.
  final SewlectHapticAction? hapticAction;
}
