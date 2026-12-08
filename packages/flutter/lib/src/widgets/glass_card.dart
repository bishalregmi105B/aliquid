import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import 'glass_layer.dart';

/// 06. **Hold** — A card made of liquid glass.
///
/// Frosts and tints whatever lies behind it with radial edge refraction and
/// 1.5x saturation boost while staying still under the pointer.
class GlassCard extends StatelessWidget {
  const GlassCard({
    required this.child,
    this.material,
    this.tint,
    this.blur,
    this.color,
    this.borderRadius,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.width,
    this.height,
    this.alignment,
    this.shadows,
    this.showShadow,
    this.onTap,
    this.optics,
    super.key,
  });

  final Widget child;
  final GlassMaterial? material;
  final double? tint;
  final double? blur;
  final Color? color;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;
  final List<BoxShadow>? shadows;
  final bool? showShadow;
  final VoidCallback? onTap;
  final GlassOptics? optics;

  static const _shadows = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 36,
      offset: Offset(0, 16.5),
    ),
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 55.9,
      offset: Offset(0, 26.4),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final theme = GlassTheme.maybeOf(context);
    final resolvedRadius =
        borderRadius ?? theme?.defaultBorderRadius ?? const BorderRadius.all(Radius.circular(28));
    final resolvedShadows =
        (showShadow ?? theme?.elevationShadow ?? true)
            ? (shadows ?? _shadows)
            : const <BoxShadow>[];
    final mergedOptics = GlassPresets.card.merge(theme?.defaultOptics).merge(optics);

    Widget card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: resolvedRadius,
        boxShadow: resolvedShadows,
      ),
      child: GlassLayer(
        material: material ?? theme?.defaultMaterial ?? GlassMaterial.clear,
        tint: tint ?? theme?.defaultTint ?? 0.85,
        blur: blur ?? theme?.defaultBlur ?? 3.0,
        color: color,
        borderRadius: resolvedRadius,
        swell: onTap != null,
        pull: false,
        isButton: onTap != null,
        cohesion: false,
        onTap: onTap,
        optics: mergedOptics,
        padding: EdgeInsets.zero,
        child: Container(
          width: width,
          height: height,
          alignment: alignment,
          padding: padding,
          child: DefaultTextStyle.merge(
            style: TextStyle(color: tokens.text),
            child: child,
          ),
        ),
      ),
    );
    if (margin != null) {
      card = Padding(padding: margin!, child: card);
    }
    return card;
  }
}
