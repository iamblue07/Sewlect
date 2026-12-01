import 'package:flutter/rendering.dart';
import 'package:sewlect_ui/src/materials/outline/surface_outline.dart';

class OutlineClipper extends CustomClipper<Path> {
  const new(this.outline);

  final SurfaceOutline outline;

  @override
  Path getClip(Size size) => outline.outerPath(Offset.zero & size);

  @override
  bool shouldReclip(OutlineClipper oldClipper) => oldClipper.outline != outline;
}
