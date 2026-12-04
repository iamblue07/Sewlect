import 'package:clock/clock.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/domain/models/conversation_summary.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class StylistHistoryEntry extends StatelessWidget {
  const new({
    required this.summary,
    required this.onOpen,
    required this.onDelete,
    super.key,
  });

  final ConversationSummary summary;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = summary.title ?? l10n.stylistUntitled;
    final updated = summary.updatedAt.toLocal();
    final now = clock.now();
    final day = DateTime(updated.year, updated.month, updated.day);

    final String date;
    if (day == DateTime(now.year, now.month, now.day)) {
      date = l10n.stylistToday;
    } else if (day == DateTime(now.year, now.month, now.day - 1)) {
      date = l10n.stylistYesterday;
    } else if (updated.year == now.year) {
      date = DateFormat.MMMd().format(updated);
    } else {
      date = DateFormat.yMMMd().format(updated);
    }

    return HistoryRow(
      title: title,
      statusLabel: switch (summary.status) {
        ConversationStatus.open => l10n.stylistStatusOpen,
        ConversationStatus.executing => l10n.stylistStatusSearching,
        ConversationStatus.complete => l10n.stylistStatusDone,
        ConversationStatus.failed => l10n.stylistStatusFailed,
      },
      active: summary.status.resumable,
      date: date,
      onPressed: onOpen,
      deleteLabel: l10n.stylistDelete(title),
      onDelete: onDelete,
    );
  }
}
