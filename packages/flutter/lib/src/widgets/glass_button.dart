import 'dart:async';

import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import '../engine/spring.dart';
import 'glass_layer.dart';

/// Size presets matching `GlassButtonSize` (`sm`, `md`, `lg`, `xl`).
enum GlassButtonSize { sm, md, lg, xl }

/// Placement of [GlassButton.icon] relative to [GlassButton.label].
enum GlassButtonIconPosition { start, end }

/// 01. **Press** — A button made of liquid glass.
///
/// Swells with wobbly out-of-phase springs under the pointer, follows a held
/// drag with rubber-band gel stretch (`pull`), and refracts what lies behind
/// it in real time on Impeller.
class GlassButton extends StatefulWidget {
  const GlassButton({
    required this.onPressed,
    this.label,
    this.child,
    this.material = GlassMaterial.clear,
    this.size = GlassButtonSize.md,
    this.icon,
    this.iconPosition = GlassButtonIconPosition.end,
    this.tint = 0.6,
    this.blur = 0.0,
    this.color,
    this.foregroundColor,
    this.borderRadius,
    this.pull = true,
    this.disabled = false,
    this.tempo,
    this.optics,
    super.key,
  });

  final FutureOr<void> Function()? onPressed;
  final String? label;
  final Widget? child;
  final GlassMaterial material;
  final GlassButtonSize size;
  final Widget? icon;
  final GlassButtonIconPosition iconPosition;
  final double tint;
  final double blur;
  final Color? color;
  final Color? foregroundColor;
  final BorderRadius? borderRadius;
  final bool pull;
  final bool disabled;
  final GlassTempo? tempo;
  final GlassOptics? optics;

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  bool _pending = false;

  Future<void> _handleTap() async {
    if (widget.disabled || _pending || widget.onPressed == null) return;
    final res = widget.onPressed!();
    if (res is Future) {
      setState(() => _pending = true);
      try {
        await res;
      } finally {
        if (mounted) setState(() => _pending = false);
      }
    }
  }

  ({double height, double px, double gap, double fontSize, double iconSize})
      get _metrics => switch (widget.size) {
            GlassButtonSize.sm => (
                height: 32.0,
                px: 16.0,
                gap: 6.0,
                fontSize: 13.0,
                iconSize: 14.0,
              ),
            GlassButtonSize.md => (
                height: 40.0,
                px: 20.0,
                gap: 8.0,
                fontSize: 14.0,
                iconSize: 16.0,
              ),
            GlassButtonSize.lg => (
                height: 48.0,
                px: 24.0,
                gap: 8.0,
                fontSize: 15.0,
                iconSize: 18.0,
              ),
            GlassButtonSize.xl => (
                height: 64.0,
                px: 32.0,
                gap: 10.0,
                fontSize: 18.0,
                iconSize: 20.0,
              ),
          };

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final m = _metrics;
    final isDisabled = widget.disabled || _pending || widget.onPressed == null;
    final fg = widget.foregroundColor ??
        (widget.material == GlassMaterial.tinted ? Colors.white : tokens.text);
    final textStyle = TextStyle(
      fontSize: m.fontSize,
      fontWeight: FontWeight.w600,
      color: fg,
      height: 1.1,
    );

    final labelWidget = widget.label != null
        ? GlassSwap(
            text: widget.label,
            style: textStyle,
            tempo: widget.tempo,
            child: null,
          )
        : (widget.child != null
            ? DefaultTextStyle.merge(
                style: textStyle,
                child: GlassSwap(tempo: widget.tempo, child: widget.child),
              )
            : null);

    final iconWidget = widget.icon == null
        ? null
        : IconTheme.merge(
            data: IconThemeData(size: m.iconSize, color: fg),
            child: GlassSwap(tempo: widget.tempo, child: widget.icon),
          );

    return Opacity(
      opacity: isDisabled ? 0.45 : 1.0,
      child: GlassLayer(
        material: widget.material,
        tint: widget.tint,
        blur: widget.blur,
        color: widget.color ??
            (widget.material == GlassMaterial.tinted ? tokens.accent : null),
        borderRadius: widget.borderRadius,
        pull: widget.pull && !isDisabled,
        swell: !isDisabled,
        optics: widget.optics,
        onTap: isDisabled ? null : _handleTap,
        child: Container(
          height: m.height,
          padding: EdgeInsets.symmetric(horizontal: m.px),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (iconWidget != null &&
                  widget.iconPosition == GlassButtonIconPosition.start) ...[
                iconWidget,
                if (labelWidget != null) SizedBox(width: m.gap),
              ],
              if (labelWidget != null) labelWidget,
              if (iconWidget != null &&
                  widget.iconPosition == GlassButtonIconPosition.end) ...[
                if (labelWidget != null) SizedBox(width: m.gap),
                iconWidget,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
