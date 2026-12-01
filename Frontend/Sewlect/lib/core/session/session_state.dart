import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';

part 'session_state.freezed.dart';

@freezed
sealed class SessionState with _$SessionState {
  const factory unknown() = SessionUnknown;

  const factory signedIn() = SessionSignedIn;

  const factory signedOut({required SignedOutReason reason}) = SessionSignedOut;
}
