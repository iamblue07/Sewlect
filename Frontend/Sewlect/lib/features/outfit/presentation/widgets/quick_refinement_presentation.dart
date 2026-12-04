import 'package:sewlect/features/outfit/presentation/state/quick_refinement.dart';
import 'package:sewlect/l10n/app_localizations.dart';

extension QuickRefinementPresentation on QuickRefinement {
  String label(AppLocalizations l10n) => switch (this) {
    QuickRefinement.moreFormal => l10n.outfitQuickMoreFormal,
    QuickRefinement.moreCasual => l10n.outfitQuickMoreCasual,
    QuickRefinement.darker => l10n.outfitQuickDarker,
    QuickRefinement.lighter => l10n.outfitQuickLighter,
    QuickRefinement.warmer => l10n.outfitQuickWarmer,
    QuickRefinement.longSleeves => l10n.outfitQuickLongSleeves,
    QuickRefinement.longer => l10n.outfitQuickLonger,
    QuickRefinement.shorter => l10n.outfitQuickShorter,
    QuickRefinement.widerLeg => l10n.outfitQuickWiderLeg,
    QuickRefinement.slimmer => l10n.outfitQuickSlimmer,
    QuickRefinement.dressier => l10n.outfitQuickDressier,
    QuickRefinement.sneakers => l10n.outfitQuickSneakers,
    QuickRefinement.boots => l10n.outfitQuickBoots,
    QuickRefinement.smaller => l10n.outfitQuickSmaller,
    QuickRefinement.cheaper => l10n.outfitQuickCheaper,
  };
}
