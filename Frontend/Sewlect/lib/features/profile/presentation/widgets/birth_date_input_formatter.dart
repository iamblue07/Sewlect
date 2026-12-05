import 'package:flutter/services.dart';

final class BirthDateInputFormatter extends TextInputFormatter {
  static const _maxDigits = 8;
  static const _separator = '/';
  static const _separatorAfter = {2, 4};

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final kept = digits.length > _maxDigits
        ? digits.substring(0, _maxDigits)
        : digits;
    final buffer = StringBuffer();
    for (var i = 0; i < kept.length; i++) {
      if (_separatorAfter.contains(i)) {
        buffer.write(_separator);
      }
      buffer.write(kept[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
