import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class StylistLoadingView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ShimmeringOrb(
        size: context.sewlect.stylist.startOrbSize,
        shimmering: true,
      ),
    );
  }
}
