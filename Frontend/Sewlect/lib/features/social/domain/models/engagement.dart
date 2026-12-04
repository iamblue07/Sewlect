import 'package:freezed_annotation/freezed_annotation.dart';

part 'engagement.freezed.dart';

@freezed
abstract class Engagement with _$Engagement {
  const factory({
    required int likeCount,
    required bool likedByViewer,
    required bool savedByViewer,
  }) = _Engagement;
}
