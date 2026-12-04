import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/domain/models/outfit_item.dart';
import 'package:sewlect/features/outfit/presentation/widgets/outfit_photos.dart';
import 'package:sewlect/features/outfit/presentation/widgets/tryon_result_view.dart';
import 'package:sewlect/features/tryon/tryon.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class OutfitHero extends ConsumerStatefulWidget {
  const new({required this.outfit, required this.onOpenPiece, super.key});

  final Outfit outfit;
  final ValueChanged<OutfitItem> onOpenPiece;

  @override
  ConsumerState<OutfitHero> createState() => _OutfitHeroState();
}

class _OutfitHeroState extends ConsumerState<OutfitHero> {
  static const _onYou = 1;

  int _selected = 0;

  @override
  void didUpdateWidget(OutfitHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.outfit.outfitId != widget.outfit.outfitId) {
      _selected = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.sewlect.spacing;
    final l10n = context.l10n;
    final outfitId = widget.outfit.outfitId;
    final provider = tryonControllerProvider(outfitId);
    ref.listen(provider.select((state) => state.phase), (_, phase) {
      if (phase is! TryonComplete && _selected != 0) {
        setState(() => _selected = 0);
      }
    });
    final render = switch (ref.watch(provider.select((state) => state.phase))) {
      TryonComplete(:final status) => status.resultImageUrl,
      _ => null,
    };

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.screenGutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (render != null) ...[
            SewlectSegmentedControl(
              segments: [l10n.lookHeroPieces, l10n.lookHeroOnYou],
              selectedIndex: _selected,
              onChanged: (index) => setState(() => _selected = index),
            ),
            SizedBox(height: spacing.s8),
          ],
          if (render != null && _selected == _onYou)
            TryonResultView(outfitId: outfitId, imageUrl: render)
          else
            OutfitPhotos(
              outfit: widget.outfit,
              onOpenPiece: widget.onOpenPiece,
            ),
        ],
      ),
    );
  }
}
