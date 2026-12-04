import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_chat_controller.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_results_controller.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_loading_view.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_results_header.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_top_bar.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class StylistResultsPage extends ConsumerWidget {
  const new({
    required this.conversationId,
    required this.onBack,
    required this.onOpenOutfit,
    required this.onStartNew,
    super.key,
  });

  final String conversationId;
  final VoidCallback onBack;
  final ValueChanged<Outfit> onOpenOutfit;
  final void Function({String? draft}) onStartNew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = stylistResultsControllerProvider(conversationId);
    final results = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final proposal = ref.watch(
      stylistChatControllerProvider(conversationId)
          .select((chat) => chat.value?.conversation?.latestProposal),
    );
    final l10n = context.l10n;
    final spacing = context.sewlect.spacing;

    Widget centered(Widget child) => Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.screenGutter),
        child: child,
      ),
    );

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StylistTopBar(
            title: l10n.stylistTitle,
            leading: SewlectIconButton.glass(
              icon: SewlectIconName.back,
              semanticLabel: l10n.stylistBack,
              onPressed: onBack,
            ),
          ),
          Expanded(
            child: switch (results) {
              AsyncValue(:final value?) when value.entries.isEmpty => centered(
                SewlectEmptyState(
                  icon: SewlectIconName.hanger,
                  title: l10n.stylistNoMatchesTitle,
                  message: l10n.stylistNoMatches,
                  actionLabel: l10n.stylistStartNewChat,
                  onAction: () => onStartNew(draft: proposal?.title),
                ),
              ),
              AsyncValue(:final value?) => FeedList(
                entries: value.entries,
                header: StylistResultsHeader(
                  title:
                      value.title ??
                      proposal?.title ??
                      l10n.stylistResultsTitle,
                  forSomeoneElse: value.forSomeoneElse,
                  count: value.entries.length,
                  summary: proposal?.summary,
                ),
                onNearEnd: () {},
                onOpen: (entry) => onOpenOutfit(entry.outfit),
                hasSwung: controller.hasSwung,
                onSwung: controller.markSwung,
                onToggleLike: (id) => unawaited(controller.toggleLike(id)),
                onToggleSave: (id) => unawaited(controller.toggleSave(id)),
                onShare: (id) =>
                    unawaited(ref.read(outfitSharerProvider).share(id, l10n)),
              ),
              AsyncValue(isLoading: false, :final error?) => centered(
                FailureErrorState(
                  error: error,
                  retrying: false,
                  onRetry: () => ref.invalidate(provider),
                ),
              ),
              _ => const StylistLoadingView(),
            },
          ),
        ],
      ),
    );
  }
}
