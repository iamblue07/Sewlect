import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';

class StylistPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        context.l10n.stylistTitle,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    );
  }
}
