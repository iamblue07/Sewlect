import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/sewlect_package.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';

class SewlectIcon extends StatelessWidget {
  const new(
    this.name, {
    this.filled = false,
    this.size,
    this.color,
    this.semanticLabel,
    super.key,
  });

  final SewlectIconName name;
  final bool filled;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final iconTheme = IconTheme.of(context);
    final resolvedSize = size ?? iconTheme.size ?? theme.icon.defaultSize;
    final resolvedColor = color ?? iconTheme.color ?? theme.colors.ink;
    final file = filled && name.hasFilled
        ? '${name.fileName}_filled'
        : name.fileName;
    return SvgPicture.asset(
      '${theme.icon.assetDirectory}/$file.svg',
      package: sewlectUiPackage,
      width: resolvedSize,
      height: resolvedSize,
      colorFilter: ColorFilter.mode(resolvedColor, BlendMode.srcIn),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
