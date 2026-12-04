import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/tryon/tryon.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class TryonResultView extends ConsumerStatefulWidget {
  const new({required this.outfitId, required this.imageUrl, super.key});

  final String outfitId;
  final Uri imageUrl;

  @override
  ConsumerState<TryonResultView> createState() => _TryonResultViewState();
}

class _TryonResultViewState extends ConsumerState<TryonResultView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_controller.loadFrontPhoto());
      }
    });
  }

  TryonController get _controller =>
      ref.read(tryonControllerProvider(widget.outfitId).notifier);

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    final provider = tryonControllerProvider(widget.outfitId);
    final front = ref.watch(provider.select((state) => state.frontPhotoUrl));
    final failed = ref.watch(
      provider.select((state) => state.resultImageFailed),
    );
    final images = ref.watch(tryonImageFactoryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height:
              MediaQuery.sizeOf(context).height *
              theme.tryon.frameHeightFraction,
          child: TryonFrame(
            image: images(widget.imageUrl),
            semanticLabel: l10n.tryonResultLabel,
            compareImage: front == null ? null : images(front),
            compareSemanticLabel: l10n.tryonPhotoLabel,
            onImageError: () =>
                unawaited(_controller.resultImageUnavailable(widget.imageUrl)),
            onCompareImageError: front == null
                ? null
                : () => unawaited(_controller.frontPhotoUnavailable(front)),
          ),
        ),
        SizedBox(height: theme.spacing.s8),
        if (failed)
          Text(
            l10n.tryonImageFailed,
            style: theme.text.label,
            textAlign: TextAlign.center,
          )
        else if (front != null)
          Text(
            l10n.tryonHoldToCompare,
            style: theme.text.labelMuted,
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}
