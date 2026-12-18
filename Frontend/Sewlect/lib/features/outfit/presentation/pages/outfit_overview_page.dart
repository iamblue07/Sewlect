import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/domain/models/outfit_item.dart';
import 'package:sewlect/features/outfit/presentation/controllers/outfit_look_provider.dart';
import 'package:sewlect/features/outfit/presentation/controllers/outfit_overview_controller.dart';
import 'package:sewlect/features/outfit/presentation/controllers/outfit_sharer_provider.dart';
import 'package:sewlect/features/outfit/presentation/state/look_pieces.dart';
import 'package:sewlect/features/outfit/presentation/state/piece_target.dart';
import 'package:sewlect/features/outfit/presentation/widgets/look_section.dart';
import 'package:sewlect/features/outfit/presentation/widgets/outfit_header.dart';
import 'package:sewlect/features/outfit/presentation/widgets/outfit_hero.dart';
import 'package:sewlect/features/outfit/presentation/widgets/outfit_summary_bar.dart';
import 'package:sewlect/features/outfit/presentation/widgets/piece_sheet.dart';
import 'package:sewlect/features/outfit/presentation/widgets/pieces_section.dart';
import 'package:sewlect/features/outfit/presentation/widgets/pinned_header.dart';
import 'package:sewlect/features/outfit/presentation/widgets/section_entrance.dart';
import 'package:sewlect/features/outfit/presentation/widgets/tryon_action_row.dart';
import 'package:sewlect/features/outfit/presentation/widgets/tryon_sheet.dart';
import 'package:sewlect/features/outfit/presentation/widgets/tryon_visibility.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/features/tryon/tryon.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class OutfitOverviewPage extends ConsumerWidget {
  const new({
    required this.outfitId,
    required this.outfit,
    required this.onBack,
    required this.onAdjust,
    super.key,
  });

  final String outfitId;
  final Outfit? outfit;
  final VoidCallback onBack;
  final ValueChanged<Outfit> onAdjust;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = outfitOverviewControllerProvider(outfitId, outfit);
    final page = ref.watch(provider);
    final gutter = context.sewlect.spacing.screenGutter;

    Widget unloaded(Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutfitTopBar(onBack: onBack),
        Expanded(child: child),
      ],
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        top: page.value == null,
        bottom: false,
        child: switch (page) {
          AsyncValue(:final value?) => _OverviewBody(
            outfit: value,
            onBack: onBack,
            onAdjust: onAdjust,
            onToggleLike: () =>
                unawaited(ref.read(provider.notifier).toggleLike()),
            onToggleSave: () =>
                unawaited(ref.read(provider.notifier).toggleSave()),
          ),
          AsyncValue(:final error?) => unloaded(
            Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(gutter),
                child: FailureErrorState(
                  error: error,
                  retrying: page.isLoading,
                  onRetry: () => ref.invalidate(provider),
                ),
              ),
            ),
          ),
          _ => unloaded(
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.all(gutter),
                child: SewlectProgressBar(
                  value: null,
                  semanticLabel: context.l10n.failureRetrying,
                ),
              ),
            ),
          ),
        },
      ),
    );
  }
}

class _OverviewBody extends ConsumerStatefulWidget {
  const new({
    required this.outfit,
    required this.onBack,
    required this.onAdjust,
    required this.onToggleLike,
    required this.onToggleSave,
  });

  final Outfit outfit;
  final VoidCallback onBack;
  final ValueChanged<Outfit> onAdjust;
  final VoidCallback onToggleLike;
  final VoidCallback onToggleSave;

  @override
  ConsumerState<_OverviewBody> createState() => _OverviewBodyState();
}

class _OverviewBodyState extends ConsumerState<_OverviewBody> {
  bool _scrolled = false;

  bool _onScroll(ScrollNotification notification) {
    final scrolled = notification.metrics.pixels > 0;
    if (notification.depth == 0 && scrolled != _scrolled) {
      setState(() => _scrolled = scrolled);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.sewlect.spacing;
    final outfit = widget.outfit;
    final provider = tryonControllerProvider(outfit.outfitId);
    final phase = ref.watch(provider.select((state) => state.phase));
    final access = TryonAccess.of(
      role: ref.watch(currentAccountProvider.select((a) => a.value?.role)),
      quota: ref.watch(provider.select((state) => state.quota)),
      premiumRequired: ref.watch(
        provider.select((state) => state.premiumRequired),
      ),
    );
    final look = ref.watch(outfitLookProvider(LookPieces.of(outfit)));
    final profile = ref.watch(currentProfileProvider).value;

    void openPiece(OutfitItem item) => unawaited(
      showPieceSheet(
        context: context,
        target: PieceTarget(
          productId: item.productId,
          role: item.role,
          action: PieceAction.none,
          basePrice: item.basePrice,
          itemId: item.itemId,
          productName: item.productName,
          imageUrl: item.imageUrl,
        ),
        onConfirm: (_) => Future.value(),
      ),
    );

    return TryonVisibility(
      outfitId: outfit.outfitId,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: CustomScrollView(
          slivers: [
            PinnedHeaderSliver(
              child: PinnedHeader(
                floating: _scrolled,
                onBack: widget.onBack,
                actions: TryonActionRow(
                  phase: phase,
                  access: access,
                  onTryOn: () => unawaited(
                    showTryonSheet(context: context, outfitId: outfit.outfitId),
                  ),
                  onAdjust: () => widget.onAdjust(outfit),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom + spacing.s12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutfitSummaryBar(
                      outfit: outfit,
                      onToggleLike: widget.onToggleLike,
                      onToggleSave: widget.onToggleSave,
                      onShare: () => unawaited(
                        ref
                            .read(outfitSharerProvider)
                            .share(outfit.outfitId, context.l10n),
                      ),
                    ),
                    SizedBox(height: spacing.s12),
                    OutfitHero(outfit: outfit, onOpenPiece: openPiece),
                    SectionEntrance(
                      order: 0,
                      child: PiecesSection(
                        outfit: outfit,
                        look: look,
                        budget: profile?.averageBudgetPerOutfit,
                        onOpenPiece: openPiece,
                      ),
                    ),
                    SectionEntrance(
                      order: 1,
                      child: LookSection(
                        look: look,
                        preferredStyles: {
                          for (final tag
                              in profile?.styleTags ?? const <StyleTag>[])
                            tag.name.trim().toLowerCase(),
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
