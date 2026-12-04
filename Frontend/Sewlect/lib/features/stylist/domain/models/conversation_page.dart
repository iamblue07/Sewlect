import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/stylist/domain/models/conversation_summary.dart';

part 'conversation_page.freezed.dart';

@freezed
abstract class ConversationPage with _$ConversationPage {
  const factory({
    required List<ConversationSummary> items,
    required int pageIndex,
    required bool hasMore,
  }) = _ConversationPage;
}
