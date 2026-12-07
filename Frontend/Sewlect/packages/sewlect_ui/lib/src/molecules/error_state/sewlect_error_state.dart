import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/button/sewlect_button.dart';
import 'package:sewlect_ui/src/atoms/button/sewlect_button_size.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/molecules/pinned_swatch/pinned_swatch.dart';

class SewlectErrorState extends StatefulWidget {
  const new({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
    this.retrying = false,
    this.busyLabel,
    this.detailsLabel,
    this.hideDetailsLabel,
    this.detail,
    this.compact = false,
    this.glyph = SewlectIconName.hanger,
    super.key,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;
  final bool retrying;
  final String? busyLabel;
  final String? detailsLabel;
  final String? hideDetailsLabel;
  final String? detail;

  /// Inline (compact) errors keep to one line; the others sit on a pinned
  /// swatch showing [glyph].
  final bool compact;
  final SewlectIconName glyph;

  @override
  State<SewlectErrorState> createState() => _SewlectErrorStateState();
}

class _SewlectErrorStateState extends State<SewlectErrorState> {
  bool _detailsOpen = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final detail = widget.detail;
    final detailsLabel = widget.detailsLabel;
    final hideDetailsLabel = widget.hideDetailsLabel;
    final hasDetails =
        detail != null && detailsLabel != null && hideDetailsLabel != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.compact) ...[
          Center(child: PinnedSwatch(glyph: widget.glyph)),
          SizedBox(height: spacing.s20),
        ],
        Text(
          widget.message,
          style: theme.text.body,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: widget.compact ? spacing.s8 : spacing.s16),
        SewlectButton.secondary(
          label: widget.retryLabel,
          size: widget.compact
              ? SewlectButtonSize.compact
              : SewlectButtonSize.regular,
          busy: widget.retrying,
          busyLabel: widget.busyLabel,
          onPressed: widget.onRetry,
        ),
        if (hasDetails) ...[
          SizedBox(height: spacing.s8),
          SewlectButton.text(
            label: _detailsOpen ? hideDetailsLabel : detailsLabel,
            size: SewlectButtonSize.compact,
            onPressed: () => setState(() => _detailsOpen = !_detailsOpen),
          ),
          if (_detailsOpen)
            Text(
              detail,
              style: theme.text.labelMuted,
              textAlign: TextAlign.center,
            ),
        ],
      ],
    );
  }
}
