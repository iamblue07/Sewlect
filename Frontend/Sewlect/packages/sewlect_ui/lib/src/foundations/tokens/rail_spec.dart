import 'package:flutter/painting.dart';

final class RailSpec {
  const new();

  double get tileWidth => 128;
  double get tileGap => 12;

  double get rowHeight => 134;
  double get headerTop => 6;
  double get headerHeight => 20;
  double get headerHorizontalPadding => 14;
  double get listTop => 28;
  double get listBottom => 8;
  double get listStartPadding => 12;
  double get itemGap => 8;
  double get pieceWidth => 72;
  double get bubbleWidth => 48;
  double get bubbleOrbSize => 36;
  double get bubbleLabelGap => 2;
  double get bubbleMinTarget => 44;
  double get bubbleDisabledOpacity => 0.5;
  double get currentRingWidth => 2.2;
  double get labelOpacity => 0.88;
  double get labelVerticalPadding => 1;
  double get priceGap => 4;
  double get seamWidth => 1.4;
  double get baseOpacity => 0.42;
  double get tintOpacity => 0.35;
  double get emptyRadius => 14;
  double get moreWidth => 56;
  double get emptyIconSize => 20;

  double get visibleRails => 2.4;
  double get visiblePieces => 2.5;

  double get menuPullThreshold => 56;
  double get menuPeek => 64;
  double get snapTolerance => 1;
  double get panelRadius => 16;
  double get panelPadding => 10;
  double get panelGap => 8;
  double get panelChipGap => 8;
  double get panelInputGap => 8;
  double get sendOrbSize => 32;
  double get sendIconSize => 16;
  double get messagePadding => 10;
  double get messageWidthFactor => 1.5;
  double get refinementChipMaxWidth => 150;
  int get placeholderCount => 3;
  Duration get keyboardSettleDelay => const Duration(milliseconds: 120);

  double rowHeightFor(double viewportHeight) => viewportHeight / visibleRails;

  double panelWidthFor(double rowWidth) => rowWidth - menuPeek;

  double settledOffsetFor(double panelWidth) => panelWidth + itemGap;

  double pieceWidthFor(double rowWidth) =>
      (rowWidth - listStartPadding - bubbleWidth - itemGap * 3) / visiblePieces;

  double get bubbleLabelSize => 9.5;
  double get currentLabelSize => 8.5;

  BorderRadius get pieceRadius => const BorderRadius.all(Radius.circular(14));
}
