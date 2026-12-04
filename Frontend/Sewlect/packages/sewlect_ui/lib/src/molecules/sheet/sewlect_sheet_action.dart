import 'package:flutter/widgets.dart';

final class SewlectSheetAction {
  const new({
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.busyLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final String? busyLabel;
}
