import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/profile/domain/models/style_tag.dart';
import 'package:sewlect/features/profile/domain/models/user_profile.dart';
import 'package:sewlect/features/profile/presentation/state/profile_draft.dart';

part 'profile_edit_state.freezed.dart';

@freezed
abstract class ProfileEditState with _$ProfileEditState {
  const factory({
    required UserProfile profile,
    required ProfileDraft saved,
    required ProfileDraft draft,
    @Default(<StyleTag>[]) List<StyleTag> tags,
    @Default(false) bool submitted,
    @Default(false) bool saving,
    AppFailure? failure,
  }) = _ProfileEditState;

  const new _();

  bool get changed => draft.differsFrom(saved);
}
