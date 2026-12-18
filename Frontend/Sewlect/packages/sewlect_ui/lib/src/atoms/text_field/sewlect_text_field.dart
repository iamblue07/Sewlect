import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/src/atoms/icon_button/sewlect_icon_button.dart';
import 'package:sewlect_ui/src/atoms/notice/sewlect_notice.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/stitched.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class SewlectTextField extends StatefulWidget {
  const new({
    required this.label,
    this.controller,
    this.hint,
    this.error,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    this.enabled = true,
    this.focusNode,
    this.maxLines = 1,
    this.inputFormatters,
    this.leadingIcon,
    this.trailing,
    super.key,
  }) : _password = false,
       showPasswordLabel = null,
       hidePasswordLabel = null;

  const new password({
    required this.label,
    required String this.showPasswordLabel,
    required String this.hidePasswordLabel,
    this.controller,
    this.hint,
    this.error,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    this.enabled = true,
    this.focusNode,
    super.key,
  }) : _password = true,
       keyboardType = TextInputType.visiblePassword,
       maxLines = 1,
       inputFormatters = null,
       leadingIcon = null,
       trailing = null;

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? error;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final FocusNode? focusNode;
  final int maxLines;
  final List<TextInputFormatter>? inputFormatters;

  /// A glyph drawn inside the field before the text, such as the search icon.
  final SewlectIconName? leadingIcon;

  /// A widget after the text, such as a clear button.
  final Widget? trailing;
  final String? showPasswordLabel;
  final String? hidePasswordLabel;
  final bool _password;

  @override
  State<SewlectTextField> createState() => _SewlectTextFieldState();
}

class _SewlectTextFieldState extends State<SewlectTextField> {
  FocusNode? _ownFocusNode;
  bool _obscured = true;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(SewlectTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_onFocusChanged);
      _focusNode.addListener(_onFocusChanged);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.field;
    final colors = theme.colors;
    final text = theme.text;
    final motion = context.sewlectMotion;
    final outline = RoundedRectOutline(theme.radii.chip);
    final obscured = widget._password && _obscured;
    final error = widget.error;

    final input = Semantics(
      label: widget.label,
      hint: error,
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        enabled: widget.enabled,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        autofillHints: widget.autofillHints,
        onSubmitted: widget.onSubmitted,
        obscureText: obscured,
        maxLines: widget.maxLines,
        inputFormatters: widget.inputFormatters,
        style: text.bodyLarge,
        decoration: InputDecoration.collapsed(
          hintText: widget.hint,
          hintStyle: text.bodyMuted,
        ),
      ),
    );

    final box = TweenAnimationBuilder<double>(
      tween: Tween(end: _focusNode.hasFocus ? 1 : 0),
      duration: motion.duration(SewlectDuration.short),
      curve: motion.curve,
      builder: (context, focus, child) => CustomPaint(
        painter: OutlineSurfacePainter(
          outline: outline,
          color: colors.white.withValues(alpha: spec.fillOpacity),
        ),
        foregroundPainter: focus > 0
            ? Stitched.painter(
                context,
                outline: outline,
                compact: true,
                color: colors.seam.withValues(alpha: colors.seam.a * focus),
              )
            : null,
        child: child,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: widget.enabled ? _focusNode.requestFocus : null,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spec.horizontalPadding,
            vertical: spec.verticalPadding,
          ),
          child: Row(
            children: [
              if (widget.leadingIcon case final icon?) ...[
                SewlectIcon(icon, color: colors.muted),
                SizedBox(width: theme.spacing.s12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: Text(widget.label, style: text.labelMuted),
                    ),
                    SizedBox(height: spec.labelGap),
                    input,
                  ],
                ),
              ),
              ?widget.trailing,
              if (widget._password)
                SewlectIconButton.plain(
                  icon: obscured ? SewlectIconName.eye : SewlectIconName.eyeOff,
                  semanticLabel: obscured
                      ? widget.showPasswordLabel!
                      : widget.hidePasswordLabel!,
                  onPressed: widget.enabled
                      ? () => setState(() => _obscured = !_obscured)
                      : null,
                ),
            ],
          ),
        ),
      ),
    );

    return Opacity(
      opacity: widget.enabled ? 1 : theme.press.disabledOpacity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          box,
          if (error != null) ...[
            SizedBox(height: spec.errorGap),
            ExcludeSemantics(child: SewlectNotice(message: error)),
          ],
        ],
      ),
    );
  }
}
