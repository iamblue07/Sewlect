import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/feedback/toast_action.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/domain/models/rail.dart';
import 'package:sewlect/features/outfit/presentation/controllers/outfit_page_controller.dart';
import 'package:sewlect/features/outfit/presentation/controllers/outfit_replacements.dart';
import 'package:sewlect/features/outfit/presentation/controllers/outfit_sharer_provider.dart';
import 'package:sewlect/features/outfit/presentation/state/outfit_page_state.dart';
import 'package:sewlect/features/outfit/presentation/state/piece_target.dart';
import 'package:sewlect/features/outfit/presentation/widgets/outfit_header.dart';
import 'package:sewlect/features/outfit/presentation/widgets/outfit_rail_view.dart';
import 'package:sewlect/features/outfit/presentation/widgets/piece_sheet.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

typedef OutfitReplace = void Function(Outfit outfit, {String? onlyFrom});

class OutfitPage extends ConsumerWidget {
  const new({
    required this.outfitId,
    required this.outfit,
    required this.onBack,
    required this.onReplace,
    super.key,
  });

  final String outfitId;
  final Outfit? outfit;
  final VoidCallback onBack;
  final OutfitReplace onReplace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = outfitPageControllerProvider(outfitId, outfit);
    final page = ref.watch(provider);
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: switch (page) {
          AsyncValue(:final value?) => _OutfitBody(
            state: value,
            outfitId: outfitId,
            initial: outfit,
            onBack: onBack,
            onReplace: onReplace,
          ),
          AsyncValue(:final error?) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutfitTopBar(onBack: onBack),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(
                      context.sewlect.spacing.screenGutter,
                    ),
                    child: FailureErrorState(
                      error: error,
                      retrying: page.isLoading,
                      onRetry: () => ref.invalidate(provider),
                    ),
                  ),
                ),
              ),
            ],
          ),
          _ => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutfitTopBar(onBack: onBack),
              Padding(
                padding: EdgeInsets.all(context.sewlect.spacing.screenGutter),
                child: SewlectProgressBar(
                  value: null,
                  semanticLabel: l10n.failureRetrying,
                ),
              ),
            ],
          ),
        },
      ),
    );
  }
}

class _OutfitBody extends ConsumerWidget {
  const new({
    required this.state,
    required this.outfitId,
    required this.initial,
    required this.onBack,
    required this.onReplace,
  });

  final OutfitPageState state;
  final String outfitId;
  final Outfit? initial;
  final VoidCallback onBack;
  final OutfitReplace onReplace;

  Widget _railView({
    required Rail rail,
    required int index,
    required double rowHeight,
    required double railWidth,
    required double pieceWidth,
    required OutfitPageController controller,
    required ValueChanged<PieceTarget> openPiece,
  }) {
    final role = rail.role;
    return OutfitRailView(
      key: ValueKey(role),
      rail: rail,
      rowHeight: rowHeight,
      railWidth: railWidth,
      pieceWidth: pieceWidth,
      tinted: index.isOdd,
      railsLoaded: state.railsLoaded,
      railsFailure: state.railsFailure,
      expanded: state.expanded.contains(role),
      loadingMore: state.loadingMore.contains(role),
      menuOpen: state.menuRole == role,
      refinement: state.refinements[role],
      onOpenPiece: openPiece,
      onSeeMore: () => unawaited(controller.seeMore(role)),
      onRetryRails: () => unawaited(controller.retryRails()),
      onOpenMenu: () => controller.openMenu(role),
      onCloseMenu: () => controller.closeMenu(role),
      onQuickRefinement: (quick) =>
          unawaited(controller.refineWithQuick(role, quick)),
      onDescribe: (prompt) =>
          unawaited(controller.refineWithDescription(role, prompt)),
      onClearRefinement: () => controller.clearRefinement(role),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(
      outfitPageControllerProvider(outfitId, initial).notifier,
    );
    final rails = state.displayRails;

    Future<void> openPiece(PieceTarget target) async {
      final previous = state.outfit;
      final toasts = ref.read(toastControllerProvider.notifier);
      final replacements = ref.read(outfitReplacementsProvider.notifier);
      final next = await showPieceSheet(
        context: context,
        target: target,
        onConfirm: (target) => switch (target.action) {
          PieceAction.swapIn => controller.swap(
            target.itemId!,
            target.productId,
          ),
          PieceAction.addToOutfit => controller.add(
            target.role,
            target.productId,
          ),
          PieceAction.remove => controller.remove(target.itemId!),
          PieceAction.none => Future.value(),
        },
      );
      if (next == null) {
        return;
      }
      toasts.show(
        (l10n) => l10n.outfitUpdated,
        action: ToastAction(
          label: (l10n) => l10n.outfitUndo,
          onPressed: () {
            replacements.undo(next: next, previous: previous);
            onReplace(previous, onlyFrom: next.outfitId);
          },
        ),
      );
      onReplace(next);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutfitHeader(
          outfit: state.outfit,
          onBack: onBack,
          onToggleLike: () => unawaited(controller.toggleLike()),
          onToggleSave: () => unawaited(controller.toggleSave()),
          onShare: () => unawaited(
            ref
                .read(outfitSharerProvider)
                .share(state.outfit.outfitId, context.l10n),
          ),
        ),
        SizedBox(height: context.sewlect.spacing.s8),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final spec = context.sewlect.rail;
              return ListView(
                padding: EdgeInsets.only(
                  bottom: math.max(
                    MediaQuery.paddingOf(context).bottom,
                    MediaQuery.viewInsetsOf(context).bottom,
                  ),
                ),
                children: [
                  for (var index = 0; index < rails.length; index++)
                    _railView(
                      rail: rails[index],
                      index: index,
                      rowHeight: spec.rowHeightFor(constraints.maxHeight),
                      railWidth: constraints.maxWidth,
                      pieceWidth: spec.pieceWidthFor(constraints.maxWidth),
                      controller: controller,
                      openPiece: openPiece,
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
