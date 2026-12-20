import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/countdown_format.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_tuning.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class StylistPauseNotice extends StatefulWidget {
  const new({required this.until, required this.onEnded, super.key});

  final DateTime until;
  final VoidCallback onEnded;

  @override
  State<StylistPauseNotice> createState() => _StylistPauseNoticeState();
}

class _StylistPauseNoticeState extends State<StylistPauseNotice> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(StylistTuning.pauseTick, (_) => _tick());
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  void _tick() {
    if (widget.until.isAfter(clock.now())) {
      setState(() {});
      return;
    }
    _ticker.cancel();
    widget.onEnded();
  }

  String _timeLeft() {
    final milliseconds = widget.until.difference(clock.now()).inMilliseconds;
    return formatCountdown(
      Duration(seconds: math.max(0, (milliseconds / 1000).ceil())),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SewlectNotice(message: l10n.stylistPaused),
        SizedBox(height: theme.spacing.s8),
        Text(
          l10n.stylistPausedCountdown(_timeLeft()),
          style: theme.text.labelStrong.copyWith(
            color: theme.colors.deepBlue,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
