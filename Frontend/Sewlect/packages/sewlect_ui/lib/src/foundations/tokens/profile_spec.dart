final class ProfileSpec {
  const new();

  double get avatarSmall => 40;
  double get avatarMedium => 56;
  double get avatarLarge => 72;
  double get avatarInitialFactor => 0.5;
  double get avatarFillOpacity => 0.7;

  double get cardPadding => 16;
  double get cardHeaderMinHeight => 32;

  double get rowMinHeight => 52;
  double get rowVerticalPadding => 8;
  double get rowIconSize => 20;
  double get rowIconGap => 12;
  double get rowValueGap => 2;
  double get dangerBorderWidth => 1.2;
  double get dangerHorizontalPadding => 12;

  double get photoAspectRatio => 0.75;
  double get photoFramePadding => 4;
  double get photoAddIconSize => 28;
  double get photoCaptionGap => 8;
  double get photoStitchInset => 6;

  double get imageTileWidth => 112;
  double get imageTileAspectRatio => 0.75;
  double get imageTileFramePadding => 4;
  double get imageTileCaptionGap => 6;
  double get imageTileGap => 12;

  int get gridColumns => 2;
  double get gridRowGap => 16;

  double get viewerMaxScale => 4;
}
