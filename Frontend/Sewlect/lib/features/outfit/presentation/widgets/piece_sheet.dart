import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/admin.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/domain/models/product_detail.dart';
import 'package:sewlect/features/outfit/presentation/controllers/product_detail_provider.dart';
import 'package:sewlect/features/outfit/presentation/state/piece_target.dart';
import 'package:sewlect/features/outfit/presentation/widgets/piece_image.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/l10n/app_localizations.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

typedef PieceConfirm = Future<Outfit?> Function(PieceTarget target);

Future<Outfit?> showPieceSheet({
  required BuildContext context,
  required PieceTarget target,
  required PieceConfirm onConfirm,
}) => showSewlectSheet<Outfit>(
  context: context,
  builder: (context) => PieceSheet(target: target, onConfirm: onConfirm),
);

class PieceSheet extends ConsumerStatefulWidget {
  const new({required this.target, required this.onConfirm, super.key});

  final PieceTarget target;
  final PieceConfirm onConfirm;

  @override
  ConsumerState<PieceSheet> createState() => _PieceSheetState();
}

class _PieceSheetState extends ConsumerState<PieceSheet> {
  bool _busy = false;

  Future<void> _confirm() async {
    setState(() => _busy = true);
    final outfit = await widget.onConfirm(widget.target);
    if (!mounted) {
      return;
    }
    if (outfit == null) {
      setState(() => _busy = false);
      return;
    }
    Navigator.of(context).pop(outfit);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.sheet;
    final l10n = context.l10n;
    final target = widget.target;
    final detail = ref.watch(productDetailProvider(target.productId));
    final callback = _busy ? null : () => unawaited(_confirm());
    final available = target.available && (detail.value?.available ?? true);
    // Only an admin can fix a piece's facts, and only a piece that has an id.
    final canFixFacts =
        target.productId.isNotEmpty &&
        ref.watch(
          currentAccountProvider.select(
            (account) => account.value?.role == AccountRole.admin,
          ),
        );

    final action = switch (target.action) {
      // A piece that has left the catalog can stay on a look but can't be
      // brought in.
      PieceAction.swapIn || PieceAction.addToOutfit when !available => null,
      PieceAction.swapIn => SewlectSheetAction(
        label: l10n.outfitSwapIn,
        busyLabel: l10n.outfitSwappingIn,
        hapticAction: SewlectHapticAction.swap,
        busy: _busy,
        onPressed: callback,
      ),
      PieceAction.addToOutfit => SewlectSheetAction(
        label: l10n.outfitAddToOutfit,
        busyLabel: l10n.outfitAdding,
        hapticAction: SewlectHapticAction.add,
        busy: _busy,
        onPressed: callback,
      ),
      PieceAction.remove => SewlectSheetAction(
        label: l10n.outfitRemoveFromOutfit,
        busyLabel: l10n.outfitRemoving,
        hapticAction: SewlectHapticAction.remove,
        busy: _busy,
        onPressed: callback,
      ),
      PieceAction.none => null,
    };

    return PopScope(
      canPop: !_busy,
      child: SewlectSheet(
        primary: target.action == PieceAction.remove ? null : action,
        secondary: target.action == PieceAction.remove ? action : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: spec.photoHeight,
              child: PieceImage(
                role: target.role,
                productId: target.productId,
                imageUrl: target.imageUrl,
                name: target.productName,
              ),
            ),
            SizedBox(height: spec.sectionGap),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    target.productName ?? l10n.outfitUnnamedPiece,
                    style: theme.text.title,
                  ),
                ),
                SizedBox(width: theme.spacing.s8),
                SewlectPrice(target.basePrice, size: SewlectPriceSize.large),
              ],
            ),
            if (!available) ...[
              SizedBox(height: theme.spacing.s8),
              Align(
                alignment: Alignment.centerLeft,
                child: SewlectChip.display(label: l10n.outfitPieceUnavailable),
              ),
            ],
            SizedBox(height: spec.sectionGap),
            switch (detail) {
              AsyncValue(:final value?) => _Details(detail: value),
              AsyncValue(:final error?) => FailureErrorState(
                error: error,
                retrying: detail.isLoading,
                onRetry: () =>
                    ref.invalidate(productDetailProvider(target.productId)),
              ),
              _ => const _DetailsSkeleton(),
            },
            if (canFixFacts) ...[
              SizedBox(height: theme.spacing.s8),
              Align(
                alignment: Alignment.centerLeft,
                child: SewlectButton.text(
                  label: l10n.wearFactsAction,
                  icon: SewlectIconName.tune,
                  size: SewlectButtonSize.compact,
                  onPressed: _busy
                      ? null
                      : () => unawaited(
                          showWearFactsSheet(
                            context,
                            productId: target.productId,
                          ),
                        ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const new({required this.detail});

  final ProductDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final description = detail.description;
    final rows = _rows(l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (description != null && description.trim().isNotEmpty) ...[
          Text(description.trim(), style: theme.text.body),
          SizedBox(height: theme.sheet.sectionGap),
        ],
        for (final (label, value) in rows)
          Padding(
            padding: EdgeInsets.only(bottom: spacing.s4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: theme.sheet.attributeLabelWidth,
                  child: Text(label, style: theme.text.labelMuted),
                ),
                Expanded(child: Text(value, style: theme.text.label)),
              ],
            ),
          ),
        if (detail.styleTags.isNotEmpty) ...[
          SizedBox(height: spacing.s8),
          Text(l10n.pieceAttributeStyles, style: theme.text.labelMuted),
          SizedBox(height: spacing.s4),
          Wrap(
            spacing: spacing.s8,
            runSpacing: spacing.s8,
            children: [
              for (final tag in detail.styleTags)
                SewlectChip.display(label: tag),
            ],
          ),
        ],
      ],
    );
  }

  List<(String, String)> _rows(AppLocalizations l10n) {
    final entries = <(String, String?)>[
      (l10n.pieceAttributeType, detail.articleType),
      (
        l10n.pieceAttributeColours,
        detail.colours.isEmpty ? null : detail.colours.join(', '),
      ),
      (l10n.pieceAttributeFit, detail.fit),
      (l10n.pieceAttributeSilhouette, detail.silhouette),
      (l10n.pieceAttributePattern, detail.pattern),
      (l10n.pieceAttributeMaterial, detail.material),
      (l10n.pieceAttributeFormality, detail.formality),
      (l10n.pieceAttributeOccasion, detail.occasion),
      (l10n.pieceAttributeSeason, detail.season),
    ];
    return [
      for (final (label, value) in entries)
        if (value != null && value.trim().isNotEmpty) (label, value.trim()),
    ];
  }
}

class _DetailsSkeleton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SewlectSkeleton.text(style: theme.text.body, lines: 3),
        SizedBox(height: theme.sheet.sectionGap),
        SewlectSkeleton.text(style: theme.text.label, lines: 4),
      ],
    );
  }
}
