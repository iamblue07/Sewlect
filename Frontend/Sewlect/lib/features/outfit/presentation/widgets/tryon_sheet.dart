import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/presentation/controllers/outfit_sharer_provider.dart';
import 'package:sewlect/features/outfit/presentation/widgets/tryon_quota_line.dart';
import 'package:sewlect/features/outfit/presentation/widgets/tryon_result_view.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/features/tryon/tryon.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

Future<void> showTryonSheet({
  required BuildContext context,
  required String outfitId,
}) => showSewlectSheet<void>(
  context: context,
  builder: (context) => TryonSheet(outfitId: outfitId),
);

class TryonSheet extends ConsumerStatefulWidget {
  const new({required this.outfitId, super.key});

  final String outfitId;

  @override
  ConsumerState<TryonSheet> createState() => _TryonSheetState();
}

class _TryonSheetState extends ConsumerState<TryonSheet> {
  bool _watchedRender = false;
  bool _confirmingRedo = false;

  TryonController get _controller =>
      ref.read(tryonControllerProvider(widget.outfitId).notifier);

  @override
  void initState() {
    super.initState();
    _watchedRender =
        ref.read(tryonControllerProvider(widget.outfitId)).phase
            is TryonRendering;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_controller.loadQuota());
        unawaited(ref.read(currentAccountProvider.notifier).refresh());
      }
    });
  }

  void _redo() {
    setState(() => _confirmingRedo = false);
    unawaited(_controller.start(fresh: true));
  }

  void _share() {
    final message = ref
        .read(outfitSharerProvider)
        .messageFor(widget.outfitId, context.l10n);
    unawaited(_controller.share(text: message.text, subject: message.subject));
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    final provider = tryonControllerProvider(widget.outfitId);
    ref.listen(provider.select((state) => state.phase), (_, phase) {
      if (phase is TryonRendering) {
        _watchedRender = true;
      }
    });
    final state = ref.watch(provider);
    final quota = state.quota;
    final exhausted = quota?.exhausted ?? false;
    final access = TryonAccess.of(
      role: ref.watch(currentAccountProvider).value?.role,
      quota: quota,
      premiumRequired: state.premiumRequired,
    );
    final free = access == TryonAccess.free;
    final locked = access == TryonAccess.locked;
    final gap = SizedBox(height: theme.tryon.contentGap);

    SewlectSheetAction start(String label, {required bool fresh}) =>
        SewlectSheetAction(
          label: label,
          busy: state.submitting,
          busyLabel: l10n.tryonStarting,
          onPressed: exhausted
              ? null
              : () => unawaited(_controller.start(fresh: fresh)),
        );

    Widget message(String text) => Text(text, style: theme.text.body);

    SewlectSheetAction? primary;
    SewlectSheetAction? secondary;
    final List<Widget> content;

    switch (state.phase) {
      case TryonChecking():
        content = [
          SewlectProgressBar(value: null, semanticLabel: l10n.tryonChecking),
        ];
      case TryonNone() || TryonFailed() when locked:
        secondary = SewlectSheetAction(
          label: l10n.tryonClose,
          onPressed: () => Navigator.of(context).pop(),
        );
        content = [const _LockedNotice(key: ValueKey('tryon-locked'))];
      case TryonNone():
        primary = start(l10n.tryonStart, fresh: false);
        content = [
          message(l10n.tryonIntro),
          if (free) ...[
            SizedBox(height: theme.spacing.s8),
            Text(l10n.tryonFreeNote, style: theme.text.labelStrong),
          ],
          if (quota != null && (!free || exhausted)) ...[
            gap,
            TryonQuotaLine(quota: quota),
          ],
        ];
      case TryonRendering(:final status):
        secondary = SewlectSheetAction(
          label: l10n.tryonClose,
          onPressed: () => Navigator.of(context).pop(),
        );
        content = [
          SewlectProgressBar(
            value: status.progress,
            semanticLabel: l10n.tryonRenderingPercent(
              (status.progress * 100).round(),
            ),
          ),
          gap,
          message(l10n.tryonRenderingHint),
        ];
      case TryonComplete() when _watchedRender:
        primary = SewlectSheetAction(
          label: l10n.tryonViewResults,
          onPressed: () => setState(() => _watchedRender = false),
        );
        content = [
          SewlectProgressBar(value: 1, semanticLabel: l10n.tryonDone),
          gap,
          message(l10n.tryonDone),
        ];
      case TryonComplete() when _confirmingRedo:
        primary = SewlectSheetAction(
          label: l10n.tryonRedo,
          busy: state.submitting,
          busyLabel: l10n.tryonStarting,
          onPressed: exhausted ? null : _redo,
        );
        secondary = SewlectSheetAction(
          label: l10n.tryonCancel,
          onPressed: () => setState(() => _confirmingRedo = false),
        );
        content = [
          message(
            free
                ? l10n.tryonRedoConfirmFree
                : quota == null
                ? l10n.tryonRedoConfirm
                : l10n.tryonRedoConfirmCount(quota.remaining),
          ),
          if (quota != null && exhausted) ...[
            gap,
            TryonQuotaLine(quota: quota),
          ],
        ];
      case TryonComplete(:final status):
        primary = SewlectSheetAction(
          label: l10n.tryonSave,
          busy: state.saving,
          busyLabel: l10n.tryonSaving,
          onPressed: () => unawaited(_controller.save()),
        );
        secondary = SewlectSheetAction(
          label: l10n.tryonShare,
          busy: state.sharing,
          busyLabel: l10n.tryonSharing,
          onPressed: _share,
        );
        content = [
          if (status.resultImageUrl case final url?)
            TryonResultView(outfitId: widget.outfitId, imageUrl: url)
          else
            message(l10n.tryonImageFailed),
          gap,
          Center(
            child: locked
                ? SewlectButton.text(
                    key: const ValueKey('tryon-redo-locked'),
                    label: l10n.tryonRedoLocked,
                    icon: SewlectIconName.lock,
                    size: SewlectButtonSize.compact,
                    onPressed: null,
                  )
                : SewlectButton.text(
                    label: l10n.tryonRedo,
                    size: SewlectButtonSize.compact,
                    onPressed: () => setState(() => _confirmingRedo = true),
                  ),
          ),
        ];
      case TryonFailed():
        primary = SewlectSheetAction(
          label: l10n.tryonTryAgain,
          busy: state.submitting,
          busyLabel: l10n.tryonStarting,
          onPressed: exhausted ? null : () => unawaited(_controller.retry()),
        );
        content = [
          message(l10n.tryonFailed),
          if (quota != null && (!free || exhausted)) ...[
            gap,
            TryonQuotaLine(quota: quota),
          ],
        ];
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.tryonSheetLabel,
      child: SewlectSheet(
        primary: primary,
        secondary: secondary,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.pollError != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(l10n.tryonPollFailed, style: theme.text.label),
                  ),
                  SewlectButton.text(
                    label: l10n.failureRetry,
                    size: SewlectButtonSize.compact,
                    onPressed: _controller.retryPoll,
                  ),
                ],
              ),
              gap,
            ],
            ...content,
          ],
        ),
      ),
    );
  }
}

class _LockedNotice extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ExcludeSemantics(
            child: AiOrb(
              size: theme.brand.panelOrbSize,
              child: Center(
                child: SewlectIcon(
                  SewlectIconName.lock,
                  size: theme.icon.inlineSize,
                  color: theme.colors.white,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: theme.spacing.s12),
        Semantics(
          header: true,
          child: Text(
            l10n.tryonLockedTitle,
            style: theme.text.titleSmall,
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: theme.spacing.s8),
        Text(
          l10n.tryonLockedBody,
          style: theme.text.body,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: theme.spacing.s8),
        Text(
          l10n.tryonLockedAsk,
          style: theme.text.labelMuted,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
