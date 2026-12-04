import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Material, MaterialType;
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/glass/glass_surface.dart';

class RailAiPanel extends StatelessWidget {
  const new({
    required this.chips,
    required this.field,
    required this.send,
    super.key,
  });

  final List<Widget> chips;
  final Widget field;
  final Widget send;

  @override
  Widget build(BuildContext context) {
    final spec = context.sewlect.rail;

    return Material(
      type: MaterialType.transparency,
      child: GlassSurface(
        radius: spec.panelRadius,
        compactStitch: true,
        padding: EdgeInsets.all(spec.panelPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var index = 0; index < chips.length; index++) ...[
                    if (index > 0) SizedBox(width: spec.panelChipGap),
                    chips[index],
                  ],
                ],
              ),
            ),
            SizedBox(height: spec.panelGap),
            Row(
              children: [
                Expanded(child: field),
                SizedBox(width: spec.panelInputGap),
                send,
              ],
            ),
          ],
        ),
      ),
    );
  }
}
