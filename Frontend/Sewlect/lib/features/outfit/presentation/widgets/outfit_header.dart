import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/presentation/widgets/outfit_summary_bar.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class OutfitHeader extends StatelessWidget {
  const new({
    required this.outfit,
    required this.onBack,
    required this.onToggleLike,
    required this.onToggleSave,
    required this.onShare,
    super.key,
  });

  final Outfit outfit;
  final VoidCallback onBack;
  final VoidCallback onToggleLike;
  final VoidCallback onToggleSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutfitTopBar(onBack: onBack),
        OutfitSummaryBar(
          outfit: outfit,
          onToggleLike: onToggleLike,
          onToggleSave: onToggleSave,
          onShare: onShare,
        ),
      ],
    );
  }
}

class OutfitTopBar extends StatelessWidget {
  const new({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.screenGutter,
        vertical: theme.spacing.s8,
      ),
      child: Row(
        children: [
          SewlectIconButton.glass(
            icon: SewlectIconName.back,
            semanticLabel: l10n.outfitBack,
            onPressed: onBack,
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                l10n.outfitTitle,
                style: theme.text.titleSmall,
                textAlign: TextAlign.end,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
