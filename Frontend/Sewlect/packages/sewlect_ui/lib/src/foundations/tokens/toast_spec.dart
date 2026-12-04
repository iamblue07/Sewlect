final class ToastSpec {
  const new();

  double get startPadding => 16;
  double get endPadding => 4;
  double get verticalPadding => 4;
  double get textVerticalPadding => 10;
  double get textEndInset => 12;
  double get detailGap => 2;
  double get errorBorderWidth => 1;
  double get enterOffset => 0.5;
  double get screenGap => 8;
  Duration get infoDisplay => const Duration(seconds: 4);
  Duration get errorDisplay => const Duration(seconds: 8);
  Duration get actionDisplay => const Duration(seconds: 6);
}
