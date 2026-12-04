import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/polling/polling_visibility.dart';
import 'package:sewlect/features/tryon/tryon.dart';

class TryonVisibility extends ConsumerWidget {
  const new({required this.outfitId, required this.child, super.key});

  final String outfitId;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PollingVisibility(
    subject: outfitId,
    onVisibility: (visible) => ref
        .read(tryonControllerProvider(outfitId).notifier)
        .setVisible(visible: visible),
    child: child,
  );
}
