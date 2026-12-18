import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_quota.dart';
import 'package:sewlect/features/tryon/presentation/state/tryon_phase.dart';

part 'tryon_state.freezed.dart';

@freezed
abstract class TryonState with _$TryonState {
  const factory({
    @Default(TryonPhase.checking()) TryonPhase phase,
    TryonQuota? quota,
    @Default(false) bool submitting,
    AppFailure? pollError,
    @Default(false) bool resultImageFailed,
    Uri? frontPhotoUrl,
    @Default(false) bool saving,
    @Default(false) bool sharing,
    @Default(false) bool premiumRequired,
  }) = _TryonState;
}
