import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/profile/presentation/controllers/avatar_editor.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// Lets the person place their face inside a circle, then uploads the square
/// that circle covers as the profile picture.
class AvatarCropPage extends ConsumerStatefulWidget {
  const new({required this.photo, required this.onClose, super.key});

  final Uint8List photo;
  final VoidCallback onClose;

  @override
  ConsumerState<AvatarCropPage> createState() => _AvatarCropPageState();
}

class _AvatarCropPageState extends ConsumerState<AvatarCropPage> {
  final TransformationController _transform = TransformationController();
  Size? _photoSize;
  double _diameter = 0;
  double _fitScale = 1;

  @override
  void initState() {
    super.initState();
    unawaited(_measure());
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  Future<void> _measure() async {
    Size? size;
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(widget.photo);
      try {
        final descriptor = await ui.ImageDescriptor.encoded(buffer);
        size = Size(descriptor.width.toDouble(), descriptor.height.toDouble());
        descriptor.dispose();
      } finally {
        buffer.dispose();
      }
    } on Exception {
      size = null;
    }
    if (!mounted) {
      return;
    }
    if (size == null || size.isEmpty) {
      ref
          .read(toastControllerProvider.notifier)
          .show(
            (l10n) => l10n.onboardingPhotoUnreadable,
            tone: ToastTone.error,
          );
      widget.onClose();
      return;
    }
    final media = MediaQuery.of(context);
    final theme = context.sewlect;
    final edge = theme.spacing.screenGutter + theme.profile.cropRingGap;
    final room = media.size.width - 2 * edge;
    final diameter = math.max<double>(
      1,
      math.min(room, media.size.height * theme.profile.cropMaxHeightFraction),
    );
    final fit = diameter / math.min(size.width, size.height);
    _transform.value = Matrix4.translationValues(
      -(size.width * fit - diameter) / 2,
      -(size.height * fit - diameter) / 2,
      0,
    );
    setState(() {
      _photoSize = size;
      _diameter = diameter;
      _fitScale = fit;
    });
  }

  /// The part of the photo, in its own pixels, that the circle covers.
  ui.Rect _region() {
    final size = _photoSize!;
    final topLeft = _transform.toScene(Offset.zero);
    final bottomRight = _transform.toScene(Offset(_diameter, _diameter));
    final region = ui.Rect.fromPoints(
      topLeft / _fitScale,
      bottomRight / _fitScale,
    );
    return region.intersect(Offset.zero & size);
  }

  Future<void> _use() async {
    final ok = await ref
        .read(avatarEditorProvider.notifier)
        .upload(widget.photo, _region());
    if (ok && mounted) {
      widget.onClose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final busy = ref.watch(avatarEditorProvider);
    final size = _photoSize;

    return PopScope(
      canPop: !busy,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SewlectPageHeader(
              title: l10n.avatarCropTitle,
              backLabel: l10n.profileBack,
              onBack: busy ? () {} : widget.onClose,
            ),
            Expanded(
              child: Center(
                child: size == null
                    ? SewlectProgressBar(
                        value: null,
                        semanticLabel: l10n.profileLoading,
                      )
                    : _CropWindow(
                        photo: widget.photo,
                        photoSize: size,
                        diameter: _diameter,
                        fitScale: _fitScale,
                        controller: _transform,
                      ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing.screenGutter),
              child: Text(
                l10n.avatarCropHint,
                style: theme.text.bodyMuted,
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                spacing.screenGutter,
                spacing.s16,
                spacing.screenGutter,
                spacing.s16 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SewlectButton.secondary(
                      label: l10n.avatarCropCancel,
                      expand: true,
                      onPressed: busy ? null : widget.onClose,
                    ),
                  ),
                  SizedBox(width: spacing.s12),
                  Expanded(
                    child: SewlectButton.primary(
                      label: l10n.avatarCropUse,
                      busy: busy,
                      busyLabel: l10n.avatarUpdating,
                      expand: true,
                      onPressed: size == null || busy ? null : _use,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CropWindow extends StatelessWidget {
  const new({
    required this.photo,
    required this.photoSize,
    required this.diameter,
    required this.fitScale,
    required this.controller,
  });

  final Uint8List photo;
  final Size photoSize;
  final double diameter;
  final double fitScale;
  final TransformationController controller;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.profile;
    final l10n = context.l10n;
    final ring = spec.cropRingGap;
    final outline = RoundedRectOutline(theme.radii.pill);

    return Semantics(
      container: true,
      label: l10n.avatarCropWindowLabel,
      child: SizedBox.square(
        dimension: diameter + 2 * ring,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: ValueListenableBuilder<Matrix4>(
                valueListenable: controller,
                builder: (context, matrix, _) {
                  final zoom = matrix.getMaxScaleOnAxis();
                  return Semantics(
                    container: true,
                    label: l10n.avatarCropZoomLabel,
                    value: '${(zoom * 100).round()}%',
                    child: ExcludeSemantics(
                      child: CustomPaint(
                        painter: _ZoomRingPainter(
                          progress: ((zoom - 1) / (spec.cropMaxScale - 1))
                              .clamp(0.0, 1.0),
                          activeColor: theme.colors.azure,
                          idleColor: theme.colors.seam.withValues(
                            alpha: spec.cropRingIdleOpacity,
                          ),
                          ticks: spec.cropRingTicks,
                          tickLength: spec.cropRingTickLength,
                          tickWidth: spec.cropRingTickWidth,
                          markerLength: spec.cropMarkerLength,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            RunningStitch(
              outline: outline,
              inset: theme.stitch.compactInset,
              color: theme.colors.white,
              strokeWidth: theme.stitch.width,
              running: false,
              child: SizedBox.square(
                dimension: diameter,
                child: ClipOval(
                  child: InteractiveViewer(
                    transformationController: controller,
                    constrained: false,
                    maxScale: spec.cropMaxScale,
                    child: Image.memory(
                      photo,
                      width: photoSize.width * fitScale,
                      height: photoSize.height * fitScale,
                      fit: BoxFit.fill,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoomRingPainter extends CustomPainter {
  const new({
    required this.progress,
    required this.activeColor,
    required this.idleColor,
    required this.ticks,
    required this.tickLength,
    required this.tickWidth,
    required this.markerLength,
  });

  final double progress;
  final Color activeColor;
  final Color idleColor;
  final int ticks;
  final double tickLength;
  final double tickWidth;
  final double markerLength;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2;
    final paint = Paint()
      ..strokeWidth = tickWidth
      ..strokeCap = StrokeCap.round;
    final reached = progress * ticks;
    for (var i = 0; i < ticks; i++) {
      final angle = -math.pi / 2 + 2 * math.pi * i / ticks;
      final direction = Offset(math.cos(angle), math.sin(angle));
      final active = i <= reached && progress > 0;
      final length = i == 0 ? markerLength : tickLength;
      paint.color = active || i == 0 ? activeColor : idleColor;
      canvas.drawLine(
        center + direction * (outer - length),
        center + direction * outer,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ZoomRingPainter old) =>
      old.progress != progress ||
      old.activeColor != activeColor ||
      old.idleColor != idleColor;
}
