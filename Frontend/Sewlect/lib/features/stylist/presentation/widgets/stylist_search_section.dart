import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/images/product_image_factory.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_results_controller.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class StylistSearchSection extends StatelessWidget {
  const new({
    required this.conversationId,
    required this.status,
    required this.slow,
    required this.onCheckAgain,
    required this.onStartNew,
    required this.onViewOutfits,
    super.key,
  });

  final String conversationId;
  final ConversationStatus status;
  final bool slow;
  final VoidCallback onCheckAgain;
  final VoidCallback onStartNew;
  final VoidCallback onViewOutfits;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (status) {
      ConversationStatus.open => const SizedBox.shrink(),
      ConversationStatus.executing when slow => ResultsCard.message(
        message: l10n.stylistSearchSlow,
        actionLabel: l10n.stylistCheckAgain,
        onAction: onCheckAgain,
      ),
      ConversationStatus.executing => ResultsCard.searching(
        message: l10n.stylistSearching,
        showOrb: false,
      ),
      ConversationStatus.failed => ResultsCard.message(
        message: l10n.stylistSearchFailed,
        actionLabel: l10n.stylistStartNewChat,
        onAction: onStartNew,
      ),
      ConversationStatus.complete => _FinishedSearch(
        conversationId: conversationId,
        onStartNew: onStartNew,
        onViewOutfits: onViewOutfits,
      ),
    };
  }
}

class _FinishedSearch extends ConsumerWidget {
  const new({
    required this.conversationId,
    required this.onStartNew,
    required this.onViewOutfits,
  });

  final String conversationId;
  final VoidCallback onStartNew;
  final VoidCallback onViewOutfits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = stylistResultsControllerProvider(conversationId);
    final results = ref.watch(provider);
    final imageFactory = ref.watch(productImageFactoryProvider);

    ImageProvider? coverOf(FeedEntry entry) {
      final item = entry.outfit.itemsHeadToToe.firstOrNull;
      final url = item?.imageUrl;
      return item == null || url == null
          ? null
          : imageFactory(url, item.productId);
    }

    return switch (results) {
      AsyncValue(:final value?) when value.entries.isEmpty =>
        ResultsCard.message(
          message: l10n.stylistNoMatches,
          actionLabel: l10n.stylistStartNewChat,
          onAction: onStartNew,
        ),
      AsyncValue(:final value?) => ResultsCard.done(
        message: l10n.stylistResultsReady,
        images: [
          for (final entry in value.entries.take(
            context.sewlect.stylist.resultsPhotoCount,
          ))
            coverOf(entry),
        ],
        actionLabel: l10n.stylistViewOutfits(value.entries.length),
        onAction: onViewOutfits,
      ),
      AsyncValue(isLoading: false, hasError: true) => ResultsCard.message(
        message: l10n.stylistResultsUnavailable,
        actionLabel: l10n.failureRetry,
        onAction: () => ref.invalidate(provider),
      ),
      _ => ResultsCard.searching(
        message: l10n.stylistResultsLoading,
        showOrb: false,
      ),
    };
  }
}
