import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/outfit/presentation/widgets/outfit_header.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class PinnedHeader extends StatelessWidget {
  const new({
    required this.floating,
    required this.onBack,
    required this.actions,
    super.key,
  });

  final bool floating;
  final VoidCallback onBack;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    return Stack(
      children: [
        if (floating)
          Positioned.fill(
            child: GlassSurface(
              tier: GlassTier.floating,
              outline: BottomRoundedOutline(theme.radii.panel),
              child: const SizedBox.expand(),
            ),
          ),
        Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top,
            bottom: spacing.s12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutfitTopBar(onBack: onBack),
              SizedBox(height: spacing.s8),
              actions,
            ],
          ),
        ),
      ],
    );
  }
}
