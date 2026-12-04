import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/skeleton/sewlect_skeleton.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';
import 'package:sewlect_ui/src/materials/tape/measuring_tape.dart';

class TryonFrame extends StatefulWidget {
  const new({
    required this.image,
    required this.semanticLabel,
    this.compareImage,
    this.compareSemanticLabel,
    this.onImageError,
    this.onCompareImageError,
    super.key,
  });

  final ImageProvider image;
  final String semanticLabel;
  final ImageProvider? compareImage;
  final String? compareSemanticLabel;
  final VoidCallback? onImageError;
  final VoidCallback? onCompareImageError;

  @override
  State<TryonFrame> createState() => _TryonFrameState();
}

class _TryonFrameState extends State<TryonFrame> {
  final Set<ImageProvider> _reported = {};
  bool _comparing = false;

  void _compare({required bool comparing}) {
    if (_comparing != comparing) {
      setState(() => _comparing = comparing);
    }
  }

  Widget _photo(ImageProvider image, VoidCallback? onError) => Image(
    key: ValueKey(image),
    image: image,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
    frameBuilder: (context, child, frame, synchronous) =>
        synchronous || frame != null
        ? child
        : const SewlectSkeleton.box(height: double.infinity, radius: 0),
    errorBuilder: (context, error, stackTrace) {
      if (_reported.add(image)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            onError?.call();
          }
        });
      }
      return const SizedBox.expand();
    },
  );

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.tryon;
    final compare = widget.compareImage;
    final comparing = _comparing && compare != null;

    final frame = DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.white,
        borderRadius: BorderRadius.circular(theme.radii.tile),
        boxShadow: [theme.shadows.soft],
      ),
      child: Padding(
        padding: EdgeInsets.all(spec.framePadding),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _photo(widget.image, widget.onImageError),
                  if (compare != null)
                    AnimatedOpacity(
                      opacity: comparing ? 1 : 0,
                      duration: context.sewlectMotion.fade(
                        SewlectDuration.short,
                      ),
                      child: ColoredBox(
                        color: theme.colors.white,
                        child: _photo(compare, widget.onCompareImageError),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: spec.tapeGap),
            const ExcludeSemantics(child: MeasuringTape(axis: Axis.vertical)),
          ],
        ),
      ),
    );

    return Semantics(
      image: true,
      label: comparing ? widget.compareSemanticLabel : widget.semanticLabel,
      onTap: compare == null ? null : () => _compare(comparing: !_comparing),
      child: compare == null
          ? frame
          : GestureDetector(
              excludeFromSemantics: true,
              onTapDown: (_) => _compare(comparing: true),
              onTapUp: (_) => _compare(comparing: false),
              onTapCancel: () => _compare(comparing: false),
              child: frame,
            ),
    );
  }
}
