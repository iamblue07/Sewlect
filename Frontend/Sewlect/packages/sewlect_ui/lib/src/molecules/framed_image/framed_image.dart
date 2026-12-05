import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/skeleton/sewlect_skeleton.dart';

class FramedImage extends StatefulWidget {
  const new({
    required this.image,
    required this.fit,
    this.alignment = Alignment.center,
    this.onError,
    super.key,
  });

  final ImageProvider image;
  final BoxFit fit;
  final Alignment alignment;
  final VoidCallback? onError;

  @override
  State<FramedImage> createState() => _FramedImageState();
}

class _FramedImageState extends State<FramedImage> {
  final Set<ImageProvider> _reported = {};

  @override
  Widget build(BuildContext context) => Image(
    key: ValueKey(widget.image),
    image: widget.image,
    fit: widget.fit,
    alignment: widget.alignment,
    width: double.infinity,
    height: double.infinity,
    excludeFromSemantics: true,
    frameBuilder: (context, child, frame, synchronous) =>
        synchronous || frame != null
        ? child
        : const SewlectSkeleton.box(height: double.infinity, radius: 0),
    errorBuilder: (context, error, stackTrace) {
      if (_reported.add(widget.image)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            widget.onError?.call();
          }
        });
      }
      return const SizedBox.expand();
    },
  );
}
