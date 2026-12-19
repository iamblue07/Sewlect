import 'package:sewlect/features/feed/domain/enums/feed_source.dart';
import 'package:sewlect/l10n/app_localizations.dart';

extension FeedSourceLabels on AppLocalizations {
  String feedSourceLabel(FeedSource source) => switch (source) {
    FeedSource.forYou => feedSourceForYou,
    FeedSource.newStyles => feedSourceNewStyles,
    FeedSource.likedByOthers => feedSourceLikedByOthers,
  };
}
