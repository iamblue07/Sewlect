import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/presentation/state/saved_list_state.dart';
import 'package:sewlect/features/outfit/presentation/state/saved_tuning.dart';
import 'package:sewlect/features/outfit/presentation/widgets/piece_image.dart';
import 'package:sewlect/features/outfit/presentation/widgets/saved_end_tile.dart';
import 'package:sewlect/features/outfit/presentation/widgets/saved_grid_delegate.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class SavedGrid extends StatelessWidget {
  const new({
    required this.state,
    required this.onOpen,
    required this.onNearEnd,
    required this.onRetry,
    super.key,
  });

  final SavedListState state;
  final ValueChanged<Outfit> onOpen;
  final VoidCallback onNearEnd;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final outfits = state.outfits;
    final failed = state.loadMoreFailure != null;
    final hasEndTile = state.loadingMore || failed || outfits.isEmpty;
    final nearEndFrom = outfits.length - SavedTuning.loadMoreLookahead;

    return GridView.builder(
      padding: savedGridPadding(context),
      gridDelegate: savedGridDelegate(context),
      itemCount: outfits.length + (hasEndTile ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= nearEndFrom && state.nextPage != null) {
          SchedulerBinding.instance.addPostFrameCallback((_) => onNearEnd());
        }
        if (index >= outfits.length) {
          return SavedEndTile(failed: failed, onRetry: onRetry);
        }
        final outfit = outfits[index];
        return SavedTile(
          key: ValueKey(outfit.outfitId),
          price: outfit.totalPrice,
          semanticLabel: l10n.savedTileLabel(
            SewlectPrice.format(outfit.totalPrice),
          ),
          onPressed: () => onOpen(outfit),
          photos: [
            for (final item in outfit.itemsHeadToToe)
              PieceImage(
                role: item.role,
                productId: item.productId,
                imageUrl: item.imageUrl,
                name: item.productName,
                size: ProductPhotoSize.smallTile,
              ),
          ],
        );
      },
    );
  }
}
