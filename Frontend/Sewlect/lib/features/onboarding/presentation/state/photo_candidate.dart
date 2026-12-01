import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/onboarding/domain/models/default_model.dart';

part 'photo_candidate.freezed.dart';

@freezed
sealed class PhotoCandidate with _$PhotoCandidate {
  const factory own(Uint8List bytes) = OwnPhotoCandidate;

  const factory model(DefaultModel model) = ModelPhotoCandidate;
}
