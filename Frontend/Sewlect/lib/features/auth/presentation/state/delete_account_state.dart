import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';

part 'delete_account_state.freezed.dart';

@freezed
abstract class DeleteAccountState with _$DeleteAccountState {
  const factory({
    @Default(false) bool deleting,
    @Default(false) bool wrongPassword,
    AppFailure? failure,
  }) = _DeleteAccountState;
}
