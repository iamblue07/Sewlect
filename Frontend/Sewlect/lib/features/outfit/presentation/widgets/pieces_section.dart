import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/images/product_image_factory.dart';
import 'package:sewlect/core/l10n/join_parts.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/domain/models/budget_standing.dart';
import 'package:sewlect/features/outfit/domain/models/look_summary.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/domain/models/outfit_item.dart';
import 'package:sewlect/features/outfit/presentation/state/outfit_look.dart';
import 'package:sewlect/features/outfit/presentation/widgets/garment_role_presentation.dart';
import 'package:sewlect/features/outfit/presentation/widgets/look_panel.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class PiecesSection extends ConsumerWidget {
  const new({
    required this.outfit,
    required this.look,
    required this.budget,
    required this.onOpenPiece,
    super.key,
  });

  final Outfit outfit;
  final OutfitLook look;
  final double? budget;
  final ValueChanged<OutfitItem> onOpenPiece;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final imageFactory = ref.watch(productImageFactoryProvider);
    final items = outfit.itemsHeadToToe;
    final budget = this.budget;
    final total = SewlectPrice.format(outfit.totalPrice);
    String part(OutfitItem item) =>
        '${item.role.title(l10n)} ${SewlectPrice.format(item.basePrice)}';

    return LookPanel(
      title: l10n.lookPiecesTitle,
      trailing: l10n.lookPiecesCount(items.length),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in items) ...[
            _row(context, item, imageFactory),
            const StitchSeam(),
          ],
          SizedBox(height: spacing.s16),
          PriceTape(
            segments: [for (final item in items) item.basePrice],
            marker: budget == null
                ? null
                : PriceTapeMarker(
                    value: budget,
                    label: SewlectPrice.format(budget),
                  ),
            startLabel: SewlectPrice.format(0),
            endLabel: total,
            semanticLabel: l10n.lookPriceBreakdown(
              items.map(part).join(', '),
              total,
            ),
          ),
          if (budget != null) ...[
            SizedBox(height: spacing.s8),
            Text.rich(
              _budgetLine(context, budget),
              style: theme.text.bodyMuted,
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    OutfitItem item,
    ProductImageFactory imageFactory,
  ) {
    final l10n = context.l10n;
    final facts = look.pieces[item.productId];
    final role = item.role.title(l10n);
    final name = item.productName ?? l10n.outfitUnnamedPiece;
    final detail = switch (facts) {
      PieceFactsLoaded(:final detail) => LookSummary.clean(
        joinParts(
          l10n,
          [
            detail.colours.firstOrNull,
            detail.material,
            detail.fit,
          ].map(LookSummary.clean),
        ),
      ),
      _ => null,
    };
    final price = SewlectPrice.format(item.basePrice);
    final url = item.imageUrl;

    return PieceRow(
      key: ValueKey(item.itemId),
      image: url == null ? null : imageFactory(url, item.productId),
      fallbackIcon: item.role.icon,
      overline: role,
      title: name,
      detail: detail,
      detailLoading: facts is PieceFactsLoading,
      unavailableLabel: item.available ? null : l10n.outfitPieceUnavailable,
      price: item.basePrice,
      semanticLabel: [
        role,
        name,
        ?detail,
        price,
        if (!item.available) l10n.outfitPieceUnavailable,
      ].join(', '),
      onPressed: () => onOpenPiece(item),
    );
  }

  TextSpan _budgetLine(BuildContext context, double budget) {
    final l10n = context.l10n;
    final limit = SewlectPrice.format(budget);
    final standing = BudgetStanding.of(
      total: outfit.totalPrice,
      budget: budget,
    );
    final amount = switch (standing) {
      BudgetUnder(:final amount) ||
      BudgetOver(:final amount) => SewlectPrice.format(amount),
      BudgetOn() => null,
    };
    final line = switch (standing) {
      BudgetUnder() => l10n.lookBudgetUnder(amount!, limit),
      BudgetOn() => l10n.lookBudgetOn,
      BudgetOver() => l10n.lookBudgetOver(amount!, limit),
    };
    final start = amount == null ? -1 : line.indexOf(amount);
    if (amount == null || start < 0) {
      return TextSpan(text: line);
    }
    return TextSpan(
      children: [
        TextSpan(text: line.substring(0, start)),
        TextSpan(text: amount, style: context.sewlect.text.titleSmall),
        TextSpan(text: line.substring(start + amount.length)),
      ],
    );
  }
}
