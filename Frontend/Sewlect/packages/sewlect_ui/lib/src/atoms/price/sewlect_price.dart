import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/price/sewlect_price_size.dart';
import 'package:sewlect_ui/src/atoms/price/sewlect_price_tone.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';

class SewlectPrice extends StatelessWidget {
  const new(
    this.amount, {
    this.size = SewlectPriceSize.medium,
    this.tone = SewlectPriceTone.ink,
    super.key,
  });

  final num amount;
  final SewlectPriceSize size;
  final SewlectPriceTone tone;

  static String format(num amount) {
    final whole = amount == amount.roundToDouble();
    return '€${whole ? amount.round() : amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final text = theme.text;
    final colors = theme.colors;
    final style = switch (size) {
      SewlectPriceSize.large => text.headline,
      SewlectPriceSize.medium => text.titleSmall,
      SewlectPriceSize.small => text.priceSmall,
    };
    return Text(
      format(amount),
      maxLines: 1,
      style: style.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
        color: switch (tone) {
          SewlectPriceTone.ink => colors.ink,
          SewlectPriceTone.accent => colors.azure,
          SewlectPriceTone.onGradient => colors.white,
        },
      ),
    );
  }
}
