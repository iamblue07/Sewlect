import 'package:sewlect/features/social/domain/models/engagement.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension InteractionStateMapper on api.InteractionStateResponse {
  Engagement toEngagement() => Engagement(
    likeCount: engagement.likeCount,
    likedByViewer: engagement.likedByViewer,
    savedByViewer: engagement.savedByViewer,
  );
}
