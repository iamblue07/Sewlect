import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/tryon/domain/enums/tryon_request_status.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_status.dart';

part 'tryon_phase.freezed.dart';

@freezed
sealed class TryonPhase with _$TryonPhase {
  const factory checking() = TryonChecking;

  const factory none() = TryonNone;

  const factory rendering(TryonStatus status) = TryonRendering;

  const factory complete(TryonStatus status) = TryonComplete;

  const factory failed() = TryonFailed;

  factory of(TryonStatus status) => switch (status.status) {
    TryonRequestStatus.pending ||
    TryonRequestStatus.processing => TryonPhase.rendering(status),
    TryonRequestStatus.complete => TryonPhase.complete(status),
    TryonRequestStatus.failed => const TryonPhase.failed(),
  };
}
