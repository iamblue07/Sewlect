abstract final class BudgetScale {
  static const min = 30;
  static const max = 400;
  static const step = 10;
  static const pieceAllowance = 1.1;
  static const currency = 'EUR';

  static const int stops = (max - min) ~/ step + 2;
  static const int noLimitIndex = stops - 1;

  static int? valueAt(int index) {
    RangeError.checkValueInInterval(index, 0, noLimitIndex, 'index');
    return index == noLimitIndex ? null : min + index * step;
  }

  static int indexOf(num? budget) {
    if (budget == null) {
      return noLimitIndex;
    }
    final index = ((budget - min) / step).round();
    return index.clamp(0, noLimitIndex - 1);
  }

  static int pieceCapFor(int budget) => (budget * pieceAllowance).round();
}
