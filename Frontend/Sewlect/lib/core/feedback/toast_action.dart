import 'package:flutter/foundation.dart';
import 'package:sewlect/core/l10n/localized_text.dart';

final class ToastAction {
  const new({required this.label, required this.onPressed});

  final LocalizedText label;
  final VoidCallback onPressed;
}
