import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/onboarding/domain/models/default_model.dart';
import 'package:sewlect/features/onboarding/presentation/state/photo_candidate.dart';
import 'package:sewlect/features/onboarding/presentation/state/profile_details_state.dart';
import 'package:sewlect/features/profile/profile.dart';

part 'profile_step_state.freezed.dart';

@freezed
abstract class ProfileStepState with _$ProfileStepState {
  const factory({
    @Default(ProfileDetailsState()) ProfileDetailsState details,
    Sex? savedSex,
    Sex? choice,
    Uint8List? ownPhoto,
    @Default(<DefaultModel>[]) List<DefaultModel> models,
    PhotoCandidate? candidate,
    @Default(false) bool photoUploaded,
    @Default(false) bool preparingPhoto,
    @Default(false) bool saving,
  }) = _ProfileStepState;

  const new _();

  bool get sexLocked => savedSex != null;

  Sex? get selectedSex => savedSex ?? choice;

  bool get hasPhoto => candidate != null || photoUploaded;

  bool get catalogMissing => details.submitted && selectedSex == null;

  bool get photoMissing => details.submitted && !hasPhoto;

  bool get isComplete => details.isValid && selectedSex != null && hasPhoto;
}
