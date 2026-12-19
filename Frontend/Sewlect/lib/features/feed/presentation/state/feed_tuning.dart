abstract final class FeedTuning {
  static const buildingDelay = Duration(milliseconds: 1500);
  static const buildingFill = Duration(seconds: 12);

  /// How long the building view is up before it adds its second line.
  static const buildingHint = Duration(seconds: 4);
  static const buildingFillCap = 0.92;
  static const loadMoreLookahead = 5;
  static const skeletonCards = 2;
  static const swingVisibleFraction = 0.5;

  /// Empty pages that still came with a cursor, in a row, before the feed
  /// counts as having nothing new.
  static const emptyPagesBeforeEnd = 2;

  /// How long "Look again" stays disabled after it found nothing.
  static const lookAgainCooldown = Duration(seconds: 10);

  /// How long the end rests before coming back to the feed asks again.
  static const exhaustedRetryAfter = Duration(seconds: 60);
  static const List<Duration> searchStages = [
    Duration.zero,
    Duration(seconds: 4),
    Duration(seconds: 9),
  ];
  static const List<double> searchStageFills = [0.35, 0.65, 0.9];
  static const searchStageTravel = Duration(seconds: 5);
}
