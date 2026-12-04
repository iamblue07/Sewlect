import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_skeleton_cards.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedSkeleton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.sewlect.spacing;
    return Semantics(
      label: context.l10n.failureRetrying,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          spacing.screenGutter,
          spacing.s16,
          spacing.screenGutter,
          spacing.s16,
        ),
        children: const [FeedSkeletonCards()],
      ),
    );
  }
}
