abstract final class FeedTuning {
  static const buildingDelay = Duration(milliseconds: 1500);
  static const buildingFill = Duration(seconds: 30);
  static const buildingFillCap = 0.92;
  static const loadMoreLookahead = 5;
  static const skeletonCards = 2;
  static const swingVisibleFraction = 0.5;
  static const List<Duration> searchStages = [
    Duration.zero,
    Duration(seconds: 4),
    Duration(seconds: 9),
  ];
  static const List<double> searchStageFills = [0.35, 0.65, 0.9];
  static const searchStageTravel = Duration(seconds: 5);
}
