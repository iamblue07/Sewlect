import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tuning.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The feed has caught its breath: nothing new to show for now, and one clear
/// way to ask again.
class FeedExhausted extends StatefulWidget {
  const new({
    required this.busy,
    required this.coolingDown,
    required this.onLookAgain,
    super.key,
  });

  final bool busy;
  final bool coolingDown;
  final VoidCallback onLookAgain;

  static const ruleWidth = 48.0;

  @override
  State<FeedExhausted> createState() => _FeedExhaustedState();
}

class _FeedExhaustedState extends State<FeedExhausted> {
  Timer? _cooldown;
  late bool _cooling = widget.coolingDown;

  @override
  void initState() {
    super.initState();
    if (_cooling) {
      _cooldown = Timer(FeedTuning.lookAgainCooldown, () {
        if (mounted) {
          setState(() => _cooling = false);
        }
      });
    }
  }

  @override
  void dispose() {
    _cooldown?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.s16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: StitchSeam(width: FeedExhausted.ruleWidth)),
          SizedBox(height: spacing.s16),
          Semantics(
            header: true,
            child: Text(
              l10n.feedEndTitle,
              style: theme.text.titleSmall,
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: spacing.s4),
          Text(
            l10n.feedEndBody,
            style: theme.text.bodyMuted,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: spacing.s16),
          Center(
            child: SewlectButton.secondary(
              label: l10n.feedLookAgain,
              busy: widget.busy,
              busyLabel: l10n.feedLookingAgain,
              onPressed: _cooling ? null : widget.onLookAgain,
            ),
          ),
        ],
      ),
    );
  }
}
