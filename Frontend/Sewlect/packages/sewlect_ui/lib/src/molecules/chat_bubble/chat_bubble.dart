import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/button/sewlect_button.dart';
import 'package:sewlect_ui/src/atoms/button/sewlect_button_size.dart';
import 'package:sewlect_ui/src/atoms/notice/sewlect_notice.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/glass/glass_surface.dart';
import 'package:sewlect_ui/src/materials/outline/bubble_outline.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class ChatBubble extends StatelessWidget {
  const new assistant({required this.text, super.key})
    : _fromUser = false,
      sending = false,
      failedMessage = null,
      retryLabel = null,
      onRetry = null;

  const new user({
    required this.text,
    this.sending = false,
    this.failedMessage,
    this.retryLabel,
    this.onRetry,
    super.key,
  }) : _fromUser = true;

  final String text;
  final bool sending;
  final String? failedMessage;
  final String? retryLabel;
  final VoidCallback? onRetry;
  final bool _fromUser;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.stylist;
    final outline = BubbleOutline(
      radius: spec.bubbleRadius,
      tailRadius: spec.bubbleTailRadius,
      tailAtEnd: _fromUser,
    );
    final padding = EdgeInsets.symmetric(
      horizontal: spec.bubbleHorizontalPadding,
      vertical: spec.bubbleVerticalPadding,
    );
    final style = theme.text.bodyLarge;
    final failedMessage = this.failedMessage;
    final retryLabel = this.retryLabel;
    final alignment = _fromUser
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart;

    final bubble = _fromUser
        ? Opacity(
            opacity: sending ? spec.bubbleSendingOpacity : 1,
            child: CustomPaint(
              painter: OutlineShadowPainter(
                outline: outline,
                shadows: [theme.shadows.compactGlow],
              ),
              child: CustomPaint(
                painter: OutlineSurfacePainter(
                  outline: outline,
                  gradient: theme.gradients.action,
                ),
                child: Padding(
                  padding: padding,
                  child: Text(
                    text,
                    style: style.copyWith(color: theme.colors.white),
                  ),
                ),
              ),
            ),
          )
        : GlassSurface(
            outline: outline,
            compactStitch: true,
            padding: padding,
            child: Text(text, style: style),
          );

    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: alignment,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * spec.bubbleMaxWidthFactor,
              ),
              child: bubble,
            ),
          ),
          if (failedMessage != null) ...[
            SizedBox(height: spec.bubbleFailedGap),
            Align(
              alignment: alignment,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(child: SewlectNotice(message: failedMessage)),
                  if (retryLabel != null) ...[
                    SizedBox(width: theme.spacing.s8),
                    SewlectButton.text(
                      label: retryLabel,
                      size: SewlectButtonSize.compact,
                      onPressed: onRetry,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
