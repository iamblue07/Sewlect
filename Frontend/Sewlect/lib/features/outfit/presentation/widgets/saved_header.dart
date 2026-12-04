import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/domain/enums/saved_segment.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class SavedHeader extends StatelessWidget {
  const new({
    required this.segment,
    required this.count,
    required this.onSegment,
    super.key,
  });

  final SavedSegment segment;
  final int? count;
  final ValueChanged<SavedSegment> onSegment;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final count = this.count;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.screenGutter,
        spacing.s8,
        spacing.screenGutter,
        spacing.s4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l10n.savedTitle, style: theme.text.display),
          ),
          Visibility(
            visible: count != null,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: Text(
              l10n.savedCount(count ?? 0),
              style: theme.text.bodyMuted,
            ),
          ),
          SizedBox(height: spacing.s8),
          SewlectSegmentedControl(
            segments: [l10n.savedSegmentSaved, l10n.savedSegmentLiked],
            selectedIndex: segment.index,
            onChanged: (index) => onSegment(SavedSegment.values[index]),
          ),
        ],
      ),
    );
  }
}
