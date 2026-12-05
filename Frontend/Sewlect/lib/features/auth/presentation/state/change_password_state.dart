import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/auth/domain/enums/password_issue.dart';

part 'change_password_state.freezed.dart';

@freezed
abstract class ChangePasswordState with _$ChangePasswordState {
  const factory({
    @Default(false) bool saving,
    @Default(false) bool currentMissing,
    @Default(false) bool currentWrong,
    PasswordIssue? newIssue,
    @Default(false) bool unchanged,
    @Default(false) bool mismatch,
    AppFailure? failure,
  }) = _ChangePasswordState;
}
