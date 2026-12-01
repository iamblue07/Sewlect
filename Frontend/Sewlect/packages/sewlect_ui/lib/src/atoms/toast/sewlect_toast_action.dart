import 'package:flutter/widgets.dart';

final class SewlectToastAction {
  const new({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;
}
