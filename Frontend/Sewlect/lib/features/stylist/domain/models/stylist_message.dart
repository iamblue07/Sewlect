import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/stylist/domain/enums/message_role.dart';
import 'package:sewlect/features/stylist/domain/models/proposal.dart';

part 'stylist_message.freezed.dart';

@freezed
abstract class StylistMessage with _$StylistMessage {
  const factory({
    required String id,
    required int sequence,
    required MessageRole role,
    required String content,
    required DateTime createdAt,
    Proposal? proposal,
  }) = _StylistMessage;
}
