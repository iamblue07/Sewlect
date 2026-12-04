import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/tryon/tryon.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class TryonQuotaLine extends StatelessWidget {
  const new({required this.quota, super.key});

  final TryonQuota quota;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final resetsAt = quota.resetsAt;
    final text = switch ((quota.exhausted, resetsAt)) {
      (false, _) => l10n.tryonQuotaLeft(quota.remaining, quota.limit),
      (true, null) => l10n.tryonQuotaUsedUp,
      (true, final resetsAt?) => l10n.tryonQuotaUsedUpUntil(
        TimeOfDay.fromDateTime(resetsAt.toLocal()).format(context),
      ),
    };
    return Text(text, style: context.sewlect.text.labelMuted);
  }
}
