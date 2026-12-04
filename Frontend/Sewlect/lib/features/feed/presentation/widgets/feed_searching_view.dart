import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tuning.dart';
import 'package:sewlect/features/feed/presentation/state/search_stage.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_skeleton_cards.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedSearchingView extends StatelessWidget {
  const new({required this.stage, super.key});

  final SearchStage stage;

  @override
  Widget build(BuildContext context) {
    final spacing = context.sewlect.spacing;
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.screenGutter,
        spacing.s20,
        spacing.screenGutter,
        MediaQuery.paddingOf(context).bottom + spacing.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TapeProgress(
            value: FeedTuning.searchStageFills[stage.index],
            caption: switch (stage) {
              SearchStage.reading => l10n.feedSearchStageReading,
              SearchStage.finding => l10n.feedSearchStageFinding,
              SearchStage.composing => l10n.feedSearchStageComposing,
            },
            semanticLabel: l10n.feedSearching,
            holding: stage == SearchStage.values.last,
            travel: FeedTuning.searchStageTravel,
          ),
          SizedBox(height: spacing.s20),
          const ExcludeSemantics(child: FeedSkeletonCards()),
        ],
      ),
    );
  }
}
