import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Colors, showModalBottomSheet;
import 'package:sewlect_ui/src/atoms/button/sewlect_button.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/glass/glass_surface.dart';
import 'package:sewlect_ui/src/materials/glass/glass_tier.dart';
import 'package:sewlect_ui/src/molecules/sheet/sewlect_sheet_action.dart';

Future<T?> showSewlectSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool dismissible = true,
  bool useRootNavigator = false,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: useRootNavigator,
  isScrollControlled: true,
  useSafeArea: true,
  isDismissible: dismissible,
  enableDrag: dismissible,
  backgroundColor: Colors.transparent,
  barrierColor: context.sewlect.colors.deepBlue.withValues(
    alpha: context.sewlect.sheet.scrimOpacity,
  ),
  elevation: 0,
  builder: builder,
);

class SewlectSheet extends StatelessWidget {
  const new({required this.child, this.primary, this.secondary, super.key});

  final Widget child;
  final SewlectSheetAction? primary;
  final SewlectSheetAction? secondary;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.sheet;
    final primary = this.primary;
    final secondary = this.secondary;
    final media = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        spec.edgeGap,
        0,
        spec.edgeGap,
        spec.edgeGap + media.viewInsets.bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: media.size.height * spec.maxHeightFraction,
        ),
        child: GlassSurface(
          tier: GlassTier.floating,
          radius: theme.radii.card,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  top: spec.handleTop,
                  bottom: spec.handleBottom,
                ),
                child: Center(
                  child: ExcludeSemantics(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colors.muted.withValues(
                          alpha: spec.handleOpacity,
                        ),
                        borderRadius: BorderRadius.circular(spec.handleHeight),
                      ),
                      child: SizedBox(
                        width: spec.handleWidth,
                        height: spec.handleHeight,
                      ),
                    ),
                  ),
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: spec.contentPadding,
                  ),
                  child: child,
                ),
              ),
              if (primary != null || secondary != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    spec.contentPadding,
                    spec.actionTop,
                    spec.contentPadding,
                    spec.contentPadding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (primary != null)
                        if (primary.danger)
                          SewlectButton.danger(
                            label: primary.label,
                            onPressed: primary.onPressed,
                            busy: primary.busy,
                            busyLabel: primary.busyLabel,
                            hapticAction: primary.hapticAction,
                            expand: true,
                          )
                        else
                          SewlectButton.primary(
                            label: primary.label,
                            onPressed: primary.onPressed,
                            busy: primary.busy,
                            busyLabel: primary.busyLabel,
                            hapticAction: primary.hapticAction,
                            expand: true,
                          ),
                      if (primary != null && secondary != null)
                        SizedBox(height: spec.actionGap),
                      if (secondary != null)
                        SewlectButton.secondary(
                          label: secondary.label,
                          onPressed: secondary.onPressed,
                          busy: secondary.busy,
                          busyLabel: secondary.busyLabel,
                          hapticAction: secondary.hapticAction,
                          expand: true,
                        ),
                    ],
                  ),
                )
              else
                SizedBox(height: spec.contentPadding),
            ],
          ),
        ),
      ),
    );
  }
}
