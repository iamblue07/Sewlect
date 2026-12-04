import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/presentation/state/saved_tuning.dart';
import 'package:sewlect/features/outfit/presentation/widgets/saved_grid_delegate.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class SavedSkeletonGrid extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final radius = context.sewlect.savedTile.frameRadius;
    return Semantics(
      label: context.l10n.failureRetrying,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: savedGridPadding(context),
        gridDelegate: savedGridDelegate(context),
        itemCount: SavedTuning.skeletonTiles,
        itemBuilder: (context, index) =>
            SewlectSkeleton.box(height: double.infinity, radius: radius),
      ),
    );
  }
}
