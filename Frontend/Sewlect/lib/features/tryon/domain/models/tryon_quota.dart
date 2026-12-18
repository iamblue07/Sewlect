import 'package:freezed_annotation/freezed_annotation.dart';

part 'tryon_quota.freezed.dart';

@freezed
abstract class TryonQuota with _$TryonQuota {
  const factory({
    required int limit,
    required int remaining,
    DateTime? resetsAt,
    @Default(false) bool freeTryonAvailable,
  }) = _TryonQuota;

  const new _();

  bool get exhausted => remaining <= 0;
}
