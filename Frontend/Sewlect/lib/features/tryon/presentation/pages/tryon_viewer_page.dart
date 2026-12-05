import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_summary.dart';
import 'package:sewlect/features/tryon/presentation/controllers/tryon_image_factory.dart';
import 'package:sewlect/features/tryon/presentation/controllers/tryon_lookup.dart';
import 'package:sewlect/features/tryon/presentation/controllers/tryon_viewer_controller.dart';
import 'package:sewlect/l10n/app_localizations.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

typedef TryonShareMessage = ({String text, String subject}) Function(
  String outfitId,
  AppLocalizations l10n,
);

class TryonViewerPage extends ConsumerWidget {
  const new({
    required this.id,
    required this.onBack,
    required this.onViewOutfit,
    required this.shareMessage,
    this.summary,
    super.key,
  });

  final String id;
  final TryonSummary? summary;
  final VoidCallback onBack;
  final ValueChanged<String> onViewOutfit;
  final TryonShareMessage shareMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.sewlect.spacing;
    final provider = tryonLookupProvider(id);
    final lookup = summary == null ? ref.watch(provider) : null;
    final tryon = summary ?? lookup?.value;

    Widget centered(Widget child) => Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.screenGutter),
        child: child,
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SewlectPageHeader(
              title: tryon == null
                  ? l10n.tryonViewerTitle
                  : DateFormat('d MMM y').format(tryon.completedAt.toLocal()),
              backLabel: l10n.tryonBack,
              onBack: onBack,
            ),
            Expanded(
              child: tryon != null
                  ? _TryonView(
                      tryon: tryon,
                      onViewOutfit: onViewOutfit,
                      shareMessage: shareMessage,
                    )
                  : switch (lookup) {
                      AsyncValue(isLoading: false, hasValue: true) => centered(
                        SewlectEmptyState(
                          icon: SewlectIconName.hanger,
                          title: l10n.tryonNotFoundTitle,
                          message: l10n.tryonNotFound,
                          actionLabel: l10n.tryonBack,
                          onAction: onBack,
                        ),
                      ),
                      AsyncValue(:final error?) => centered(
                        FailureErrorState(
                          error: error,
                          retrying: lookup.isLoading,
                          onRetry: () => ref.invalidate(provider),
                        ),
                      ),
                      _ => centered(
                        SewlectProgressBar(
                          value: null,
                          semanticLabel: l10n.tryonHistoryLoading,
                        ),
                      ),
                    },
            ),
          ],
        ),
      ),
    );
  }
}

class _TryonView extends ConsumerWidget {
  const new({
    required this.tryon,
    required this.onViewOutfit,
    required this.shareMessage,
  });

  final TryonSummary tryon;
  final ValueChanged<String> onViewOutfit;
  final TryonShareMessage shareMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final provider = tryonViewerControllerProvider(tryon);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final images = ref.watch(tryonImageFactoryProvider);
    final outfitId = tryon.outfitId;
    final url = state.imageUrl;

    void share() {
      final message = outfitId == null ? null : shareMessage(outfitId, l10n);
      unawaited(
        controller.share(text: message?.text, subject: message?.subject),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.screenGutter,
        spacing.s8,
        spacing.screenGutter,
        spacing.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: GlassSurface(
              radius: theme.radii.card,
              padding: EdgeInsets.all(spacing.s8),
              child: state.imageFailed
                  ? Center(
                      child: Text(
                        l10n.tryonImageFailed,
                        style: theme.text.label,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(theme.radii.tile),
                      child: InteractiveViewer(
                        maxScale: theme.profile.viewerMaxScale,
                        child: Image(
                          key: ValueKey(url),
                          image: images(url),
                          fit: BoxFit.contain,
                          semanticLabel: l10n.tryonResultLabel,
                          frameBuilder: (context, child, frame, immediate) =>
                              frame == null && !immediate
                              ? const SewlectSkeleton.box(
                                  height: double.infinity,
                                )
                              : child,
                          errorBuilder: (context, error, stackTrace) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (context.mounted) {
                                unawaited(controller.imageUnavailable(url));
                              }
                            });
                            return const SizedBox.expand();
                          },
                        ),
                      ),
                    ),
            ),
          ),
          SizedBox(height: spacing.s12),
          Row(
            children: [
              Expanded(
                child: SewlectButton.secondary(
                  label: l10n.tryonSave,
                  busy: state.saving,
                  busyLabel: l10n.tryonSaving,
                  expand: true,
                  onPressed: () => unawaited(controller.save()),
                ),
              ),
              SizedBox(width: spacing.s8),
              Expanded(
                child: SewlectButton.secondary(
                  label: l10n.tryonShare,
                  icon: SewlectIconName.share,
                  busy: state.sharing,
                  busyLabel: l10n.tryonSharing,
                  expand: true,
                  onPressed: share,
                ),
              ),
            ],
          ),
          if (outfitId != null) ...[
            SizedBox(height: spacing.s8),
            SewlectButton.primary(
              label: l10n.tryonViewOutfit,
              expand: true,
              onPressed: () => onViewOutfit(outfitId),
            ),
          ],
        ],
      ),
    );
  }
}
