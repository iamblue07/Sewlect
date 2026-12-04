import 'dart:math' as math;

import 'package:sewlect/features/social/domain/models/engagement.dart';

enum EngagementToggle {
  like,
  save;

  bool isOn(Engagement engagement) => switch (this) {
    like => engagement.likedByViewer,
    save => engagement.savedByViewer,
  };

  Engagement apply(Engagement engagement, {required bool on}) => switch (this) {
    like => engagement.copyWith(
      likedByViewer: on,
      likeCount: math.max(0, engagement.likeCount + (on ? 1 : -1)),
    ),
    save => engagement.copyWith(savedByViewer: on),
  };

  Engagement merge(Engagement current, Engagement server) => switch (this) {
    like => current.copyWith(
      likedByViewer: server.likedByViewer,
      likeCount: server.likeCount,
    ),
    save => current.copyWith(savedByViewer: server.savedByViewer),
  };

  Engagement revert(Engagement current, Engagement before) => switch (this) {
    like => current.copyWith(
      likedByViewer: before.likedByViewer,
      likeCount: before.likeCount,
    ),
    save => current.copyWith(savedByViewer: before.savedByViewer),
  };
}
