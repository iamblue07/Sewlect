import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// A small tape gauge for how likely a product's value is right. A score below
/// its threshold is drawn in azure with a pin at the end of the fill.
class ScoreGauge extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.threshold,
    required this.valueLabel,
    super.key,
  });

  final String label;
  final double value;
  final double threshold;
  final String valueLabel;

  static const _labelWidth = 92.0;
  static const _valueWidth = 36.0;
  static const _height = 12.0;

  bool get low => value < threshold;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final colors = theme.colors;
    final spacing = theme.spacing;
    final spec = theme.admin;
    final fraction = value.clamp(0, 1).toDouble();

    return Semantics(
      label: label,
      value: valueLabel,
      child: ExcludeSemantics(
        child: Row(
          children: [
            SizedBox(
              width: _labelWidth,
              child: Text(
                label,
                style: low ? theme.text.labelStrong : theme.text.labelMuted,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: spacing.s8),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  return SizedBox(
                    height: theme.pin.headSize,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.centerLeft,
                      children: [
                        SizedBox(
                          height: _height,
                          width: width,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.ice,
                              borderRadius: BorderRadius.circular(
                                theme.tape.radius,
                              ),
                              border: Border.all(color: colors.white),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: _height,
                          width: width * fraction,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: low
                                  ? colors.azure
                                  : colors.deepBlue.withValues(
                                      alpha: spec.gaugeFillOpacity,
                                    ),
                              borderRadius: BorderRadius.circular(
                                theme.tape.radius,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: width * threshold.clamp(0, 1).toDouble(),
                          child: SizedBox(
                            width: spec.gaugeThresholdWidth,
                            height: theme.pin.headSize,
                            child: ColoredBox(
                              color: colors.deepBlue.withValues(
                                alpha: spec.gaugeThresholdOpacity,
                              ),
                            ),
                          ),
                        ),
                        if (low)
                          Positioned(
                            left: (width * fraction - theme.pin.headSize / 2)
                                .clamp(0, width - theme.pin.headSize)
                                .toDouble(),
                            child: const Pin(),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SizedBox(width: spacing.s8),
            SizedBox(
              width: _valueWidth,
              child: Text(
                valueLabel,
                style: theme.text.tapeNumerals,
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
