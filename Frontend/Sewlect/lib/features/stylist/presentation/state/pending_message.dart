import 'package:freezed_annotation/freezed_annotation.dart';

part 'pending_message.freezed.dart';

@freezed
abstract class PendingMessage with _$PendingMessage {
  const factory({required String text, @Default(false) bool failed}) =
      _PendingMessage;
}
