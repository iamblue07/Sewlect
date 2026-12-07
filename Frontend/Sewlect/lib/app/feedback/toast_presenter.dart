import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/feedback/toast_request.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class ToastPresenter extends StatefulWidget {
  const new({required this.request, required this.onDismissed, super.key});

  final ToastRequest request;
  final VoidCallback onDismissed;

  @override
  State<ToastPresenter> createState() => _ToastPresenterState();
}

class _ToastPresenterState extends State<ToastPresenter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(vsync: this);
  late final CurvedAnimation _curved;
  Timer? _timer;
  bool _started = false;
  bool _leaving = false;
  bool _detailsOpen = false;
  bool _copied = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    final motion = context.sewlectMotion;
    _curved = CurvedAnimation(parent: _entrance, curve: motion.curve);
    _entrance.duration = motion.fade(SewlectDuration.medium);
    _entrance.forward();
    if (widget.request.tone == ToastTone.error) {
      unawaited(SewlectHaptics.action(SewlectHapticAction.error));
    }
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        widget.request.message(context.l10n),
        Directionality.of(context),
      ),
    );
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _curved.dispose();
    _entrance.dispose();
    super.dispose();
  }

  void _startTimer() {
    final spec = context.sewlect.toast;
    _timer?.cancel();
    final request = widget.request;
    final display = request.action != null
        ? spec.actionDisplay
        : switch (request.tone) {
            ToastTone.info => spec.infoDisplay,
            ToastTone.error => spec.errorDisplay,
          };
    _timer = Timer(display, () => unawaited(_leave()));
  }

  Future<void> _leave() async {
    if (_detailsOpen || _leaving) {
      return;
    }
    _leaving = true;
    await _entrance.reverse();
    if (mounted) {
      widget.onDismissed();
    }
  }

  void _toggleDetails() {
    setState(() => _detailsOpen = !_detailsOpen);
    if (_detailsOpen) {
      _timer?.cancel();
    } else {
      _startTimer();
    }
  }

  Future<void> _copy(String correlationId) async {
    await Clipboard.setData(ClipboardData(text: correlationId));
    if (mounted) {
      setState(() => _copied = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.sewlectMotion;
    final spec = context.sewlect.toast;
    final l10n = context.l10n;
    final request = widget.request;
    final correlationId = request.correlationId;

    final toast = SewlectToast(
      message: request.message(l10n),
      tone: switch (request.tone) {
        ToastTone.info => SewlectToastTone.info,
        ToastTone.error => SewlectToastTone.error,
      },
      action: switch ((request.action, correlationId)) {
        (final action?, _) => SewlectToastAction(
          label: action.label(l10n),
          onPressed: () {
            action.onPressed();
            unawaited(_leave());
          },
        ),
        (null, _?) => SewlectToastAction(
          label: _detailsOpen ? l10n.toastHideDetails : l10n.toastDetails,
          onPressed: _toggleDetails,
        ),
        _ => null,
      },
      detail: _detailsOpen && correlationId != null && request.action == null
          ? l10n.toastReference(correlationId)
          : null,
      detailAction: correlationId == null || request.action != null
          ? null
          : SewlectToastAction(
              label: _copied ? l10n.toastCopied : l10n.toastCopy,
              onPressed: () => unawaited(_copy(correlationId)),
            ),
    );

    return Dismissible(
      key: ValueKey(request.id),
      onDismissed: (_) => widget.onDismissed(),
      child: FadeTransition(
        opacity: _curved,
        child: motion.reduced
            ? toast
            : SlideTransition(
                position: Tween(
                  // In from the edge it sits at.
                  begin: Offset(
                    0,
                    request.atTop ? -spec.enterOffset : spec.enterOffset,
                  ),
                  end: Offset.zero,
                ).animate(_curved),
                child: toast,
              ),
      ),
    );
  }
}
