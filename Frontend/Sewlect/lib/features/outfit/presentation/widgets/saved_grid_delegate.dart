import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/outfit/presentation/state/saved_tuning.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

SliverGridDelegate savedGridDelegate(BuildContext context) {
  final spec = context.sewlect.savedTile;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: SavedTuning.columns,
    crossAxisSpacing: spec.columnGap,
    mainAxisSpacing: spec.rowGap,
    childAspectRatio: spec.aspectRatio,
  );
}

EdgeInsets savedGridPadding(BuildContext context) {
  final spacing = context.sewlect.spacing;
  return EdgeInsets.fromLTRB(
    spacing.screenGutter,
    spacing.s12,
    spacing.screenGutter,
    MediaQuery.paddingOf(context).bottom + spacing.s16,
  );
}
