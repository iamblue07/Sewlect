import 'package:material_ui/material_ui.dart';

/// One line of text that gives up its middle when it is too long, so the start
/// and the end of an email both stay readable.
class MiddleEllipsisText extends StatelessWidget {
  const new(this.text, {required this.style, super.key});

  final String text;
  final TextStyle style;

  static const _ellipsis = '…';

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        bool fits(String candidate) {
          final painter = TextPainter(
            text: TextSpan(text: candidate, style: style),
            maxLines: 1,
            textDirection: direction,
            textScaler: scaler,
          )..layout();
          final width = painter.width;
          painter.dispose();
          return width <= constraints.maxWidth;
        }

        var shown = text;
        if (!fits(text)) {
          var low = 1;
          var high = text.length - 1;
          shown = _ellipsis;
          while (low <= high) {
            final kept = (low + high) ~/ 2;
            final head = (kept + 1) ~/ 2;
            final candidate =
                '${text.substring(0, head)}$_ellipsis'
                '${text.substring(text.length - (kept - head))}';
            if (fits(candidate)) {
              shown = candidate;
              low = kept + 1;
            } else {
              high = kept - 1;
            }
          }
        }
        return Semantics(
          label: text,
          child: ExcludeSemantics(
            child: Text(shown, style: style, maxLines: 1, softWrap: false),
          ),
        );
      },
    );
  }
}
