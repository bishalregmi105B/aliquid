import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import 'glass_layer.dart';

/// Size presets for [GlassButtonGroup].
enum GlassButtonGroupSize { sm, md, lg }

/// Layout axis for [GlassButtonGroup].
enum GlassButtonGroupOrientation { horizontal, vertical }

class _ButtonGroupScope extends InheritedWidget {
  const _ButtonGroupScope({
    required this.size,
    required this.vertical,
    required this.foregroundColor,
    required super.child,
  });

  final GlassButtonGroupSize size;
  final bool vertical;
  final Color foregroundColor;

  static _ButtonGroupScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ButtonGroupScope>();
  }

  @override
  bool updateShouldNotify(_ButtonGroupScope oldWidget) =>
      size != oldWidget.size ||
      vertical != oldWidget.vertical ||
      foregroundColor != oldWidget.foregroundColor;
}

/// 11. **Share** — Related actions sharing one unified body of liquid glass.
///
/// Supports horizontal pill or vertical rounded-stack layouts, separators,
/// static group text, and icon items that reveal their labels on hover/focus.
class GlassButtonGroup extends StatelessWidget {
  const GlassButtonGroup({
    required this.children,
    this.orientation = GlassButtonGroupOrientation.horizontal,
    this.size = GlassButtonGroupSize.md,
    this.material = GlassMaterial.tinted,
    this.tint = 0.6,
    this.color,
    this.foregroundColor,
    this.disabled = false,
    super.key,
  });

  final List<Widget> children;
  final GlassButtonGroupOrientation orientation;
  final GlassButtonGroupSize size;
  final GlassMaterial material;
  final double tint;
  final Color? color;
  final Color? foregroundColor;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final vertical = orientation == GlassButtonGroupOrientation.vertical;
    final pad = size == GlassButtonGroupSize.sm ? 2.0 : 4.0;
    final stackedRadius = switch (size) {
      GlassButtonGroupSize.sm => 16.0,
      GlassButtonGroupSize.md => 20.0,
      GlassButtonGroupSize.lg => 24.0,
    };
    final radius = vertical
        ? BorderRadius.circular(stackedRadius)
        : BorderRadius.circular(999);
    final bgCol = color ??
        (material == GlassMaterial.tinted
            ? (Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF2C2C2E)
                : Colors.white)
            : null);
    final fg = foregroundColor ?? tokens.text;

    return Opacity(
      opacity: disabled ? 0.45 : 1.0,
      child: GlassLayer(
        material: material,
        tint: tint,
        color: bgCol,
        borderRadius: radius,
        swell: !disabled,
        pull: !disabled,
        optics: vertical
            ? const GlassOptics(shadowOffset: 0.35, shadowSoftness: 0.35)
            : null,
        child: Padding(
          padding: EdgeInsets.all(pad),
          child: _ButtonGroupScope(
            size: size,
            vertical: vertical,
            foregroundColor: fg,
            child: vertical
                ? IntrinsicWidth(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: children,
                  ),
          ),
        ),
      ),
    );
  }
}

/// One action item inside a [GlassButtonGroup].
class GlassButtonGroupItem extends StatefulWidget {
  const GlassButtonGroupItem({
    required this.onPressed,
    this.icon,
    this.label,
    this.reveal,
    this.disabled = false,
    super.key,
  });

  final VoidCallback? onPressed;
  final Widget? icon;
  final String? label;

  /// When set on an icon-only item, reveals this word beside the icon on
  /// hover or focus.
  final String? reveal;
  final bool disabled;

  @override
  State<GlassButtonGroupItem> createState() => _GlassButtonGroupItemState();
}

class _GlassButtonGroupItemState extends State<GlassButtonGroupItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scope = _ButtonGroupScope.maybeOf(context);
    final size = scope?.size ?? GlassButtonGroupSize.md;
    final fg = scope?.foregroundColor ?? GlassTokens.of(context).text;

    final ({double h, double px, double gap, double fontSize, double iconSize})
        m = switch (size) {
      GlassButtonGroupSize.sm => (
          h: 28.0,
          px: 12.0,
          gap: 6.0,
          fontSize: 13.0,
          iconSize: 14.0,
        ),
      GlassButtonGroupSize.md => (
          h: 32.0,
          px: 14.0,
          gap: 8.0,
          fontSize: 14.0,
          iconSize: 16.0,
        ),
      GlassButtonGroupSize.lg => (
          h: 40.0,
          px: 18.0,
          gap: 8.0,
          fontSize: 15.0,
          iconSize: 18.0,
        ),
    };

    final iconWidget = widget.icon == null
        ? null
        : IconTheme.merge(
            data: IconThemeData(size: m.iconSize, color: fg),
            child: widget.icon!,
          );
    final textStyle = TextStyle(
      fontSize: m.fontSize,
      fontWeight: FontWeight.w600,
      color: fg,
    );

    final isReveal = widget.reveal != null && iconWidget != null;
    final horizontalPad = isReveal ? (_hovered ? m.px : 8.0) : m.px;

    return MouseRegion(
      cursor: widget.disabled ? SystemMouseCursors.forbidden : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.disabled ? null : widget.onPressed,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: GlassReveal.duration,
          curve: GlassReveal.curve,
          height: m.h,
          constraints: BoxConstraints(minWidth: m.h),
          padding: EdgeInsets.symmetric(horizontal: horizontalPad),
          alignment: Alignment.center,
          child: isReveal
              ? GlassReveal(
                  icon: iconWidget,
                  word: Text(widget.reveal!, style: textStyle),
                  shown: _hovered,
                  gap: m.gap,
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (iconWidget != null) iconWidget,
                    if (iconWidget != null && widget.label != null)
                      SizedBox(width: m.gap),
                    if (widget.label != null)
                      GlassSwap(text: widget.label, style: textStyle, child: null),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Hairline divider inside a [GlassButtonGroup].
class GlassButtonGroupSeparator extends StatelessWidget {
  const GlassButtonGroupSeparator({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = _ButtonGroupScope.maybeOf(context);
    final vertical = scope?.vertical ?? false;
    final fg = scope?.foregroundColor ?? GlassTokens.of(context).text;
    final lineColor = fg.withValues(alpha: 0.2);

    if (vertical) {
      return Container(
        height: 1,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        color: lineColor,
      );
    }

    final ruleH = switch (scope?.size ?? GlassButtonGroupSize.md) {
      GlassButtonGroupSize.sm => 14.0,
      GlassButtonGroupSize.md => 16.0,
      GlassButtonGroupSize.lg => 20.0,
    };
    return Container(
      width: 1,
      height: ruleH,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      color: lineColor,
    );
  }
}

/// Non-interactive label/unit text inside a [GlassButtonGroup].
class GlassButtonGroupText extends StatelessWidget {
  const GlassButtonGroupText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scope = _ButtonGroupScope.maybeOf(context);
    final fg = scope?.foregroundColor ?? GlassTokens.of(context).text;
    final fontSize = switch (scope?.size ?? GlassButtonGroupSize.md) {
      GlassButtonGroupSize.sm => 13.0,
      GlassButtonGroupSize.md => 14.0,
      GlassButtonGroupSize.lg => 15.0,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
          color: fg.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}
