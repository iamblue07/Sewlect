import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class StylistSummary extends StatefulWidget {
  const new({required this.text, super.key});

  final String text;

  @override
  State<StylistSummary> createState() => _StylistSummaryState();
}

class _StylistSummaryState extends State<StylistSummary> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    final style = theme.text.bodyMuted;
    final maxLines = theme.stylist.summaryMaxLines;

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(
            text: widget.text,
            style: DefaultTextStyle.of(context).style.merge(style),
          ),
          maxLines: maxLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();
        final inset = theme.button.compactHorizontalPadding;
        final outdent = switch (Directionality.of(context)) {
          TextDirection.ltr => -inset,
          TextDirection.rtl => inset,
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.text,
              style: style,
              maxLines: _expanded ? null : maxLines,
              overflow: _expanded ? null : TextOverflow.ellipsis,
            ),
            if (overflows)
              Transform.translate(
                offset: Offset(outdent, 0),
                child: SewlectButton.text(
                  label: _expanded ? l10n.stylistLess : l10n.stylistMore,
                  size: SewlectButtonSize.compact,
                  onPressed: () => setState(() => _expanded = !_expanded),
                ),
              ),
          ],
        );
      },
    );
  }
}
