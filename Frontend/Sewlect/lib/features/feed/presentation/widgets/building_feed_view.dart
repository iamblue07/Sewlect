import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/feed/presentation/controllers/building_feed_styles.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tuning.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class BuildingFeedView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final reduced = context.sewlectMotion.reduced;
    final styles = ref.watch(buildingFeedStylesProvider).value ?? const [];

    final bar = reduced
        ? SewlectProgressBar(value: null, semanticLabel: l10n.feedBuildingTitle)
        : TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: FeedTuning.buildingFillCap),
            duration: FeedTuning.buildingFill,
            builder: (context, value, _) => SewlectProgressBar(
              value: value,
              semanticLabel: l10n.feedBuildingTitle,
            ),
          );

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.screenGutter),
        child: GlassSurface(
          radius: theme.radii.panel,
          padding: EdgeInsets.all(spacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: AiOrb(size: theme.brand.panelOrbSize)),
              SizedBox(height: spacing.s16),
              Semantics(
                header: true,
                child: Text(
                  l10n.feedBuildingTitle,
                  style: theme.text.title,
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: spacing.s8),
              Text(
                l10n.feedBuildingLine,
                style: theme.text.bodyMuted,
                textAlign: TextAlign.center,
              ),
              if (styles.isNotEmpty) ...[
                SizedBox(height: spacing.s16),
                _StyleTags(names: styles),
              ],
              SizedBox(height: spacing.s20),
              bar,
            ],
          ),
        ),
      ),
    );
  }
}

class _StyleTags extends StatelessWidget {
  const new({required this.names});

  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final spacing = context.sewlect.spacing;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: spacing.s8,
      runSpacing: spacing.s8,
      children: [
        for (final name in names)
          SewlectChip.display(label: name, selected: true),
      ],
    );
  }
}
