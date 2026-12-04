import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';

part 'conversation_summary.freezed.dart';

@freezed
abstract class ConversationSummary with _$ConversationSummary {
  const factory({
    required String id,
    required ConversationStatus status,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? title,
  }) = _ConversationSummary;
}
