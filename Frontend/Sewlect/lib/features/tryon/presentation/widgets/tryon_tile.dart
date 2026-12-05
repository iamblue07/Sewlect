import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_summary.dart';
import 'package:sewlect/features/tryon/presentation/controllers/tryon_history_controller.dart';
import 'package:sewlect/features/tryon/presentation/controllers/tryon_image_factory.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class TryonTile extends ConsumerWidget {
  const new({required this.tryon, required this.onOpen, super.key});

  final TryonSummary tryon;
  final ValueChanged<TryonSummary> onOpen;

  static String dateOf(TryonSummary tryon) =>
      DateFormat('d MMM').format(tryon.completedAt.toLocal());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = dateOf(tryon);
    final images = ref.watch(tryonImageFactoryProvider);
    return SewlectImageTile(
      image: images(tryon.imageUrl),
      caption: date,
      semanticLabel: context.l10n.tryonFromDate(date),
      onPressed: () => onOpen(tryon),
      onImageError: () => unawaited(
        ref
            .read(tryonHistoryControllerProvider.notifier)
            .imageUnavailable(tryon),
      ),
    );
  }
}
