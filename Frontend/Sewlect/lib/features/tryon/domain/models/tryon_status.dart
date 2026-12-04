import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/tryon/domain/enums/tryon_request_status.dart';

part 'tryon_status.freezed.dart';

@freezed
abstract class TryonStatus with _$TryonStatus {
  const factory({
    required String requestId,
    required TryonRequestStatus status,
    required int totalSteps,
    required int completedSteps,
    Uri? resultImageUrl,
    String? currentProductId,
  }) = _TryonStatus;

  const new _();

  bool get inFlight =>
      status == TryonRequestStatus.pending ||
      status == TryonRequestStatus.processing;

  double get progress =>
      totalSteps <= 0 ? 0 : (completedSteps / totalSteps).clamp(0, 1);
}
