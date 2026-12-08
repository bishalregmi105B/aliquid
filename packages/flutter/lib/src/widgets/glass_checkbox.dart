import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../engine/glass_lens_renderer.dart';
import '../engine/glass_optics.dart';
import '../engine/spring.dart';

/// Size presets for [GlassCheckbox] and [GlassRadioGroup].
enum GlassCheckboxSize { sm, md, lg }

/// Corner style for [GlassCheckbox].
enum GlassCheckboxShape { rounded, circle }

/// 09. **Tick** — A checkbox made of a clear overhanging liquid glass cap over
/// a recessed box whose checkmark draws itself beneath the glass.
class GlassCheckbox extends StatefulWidget {
  const GlassCheckbox({
    required this.checked,
    required this.onChanged,
    this.label,
    this.description,
    this.color,
    this.shape = GlassCheckboxShape.rounded,
    this.size = GlassCheckboxSize.md,
    this.disabled = false,
    this.swell = 1.18,
    super.key,
  });

  final bool checked;
  final ValueChanged<bool> onChanged;
  final String? label;
  final String? description;
  final Color? color;
  final GlassCheckboxShape shape;
  final GlassCheckboxSize size;
  final bool disabled;
  final double swell;

  @override
  State<GlassCheckbox> createState() => _GlassCheckboxState();
}

class _GlassCheckboxState extends State<GlassCheckbox>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  final _fill = GlassSpring();
  final _press = GlassSpring();
  bool _pressed = false;

  static const _boxUnits = 100.0;
  static const _cap = 1.2;
  static const _restBend = 0.55;

  double get _boxSize => switch (widget.size) {
        GlassCheckboxSize.sm => 18.0,
        GlassCheckboxSize.md => 22.0,
        GlassCheckboxSize.lg => 28.0,
      };

  @override
  void initState() {
    super.initState();
    _fill.reset(widget.checked ? 1.0 : 0.0);
    _ticker = createTicker(_onTick);
  }

  @override
  void didUpdateWidget(covariant GlassCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.checked != oldWidget.checked) _wake();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _wake() {
    if (!mounted) return;
    if (!_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTick == Duration.zero
        ? 1.0 / 60.0
        : ((elapsed - _lastTick).inMicroseconds / 1e6).clamp(0.001, 0.033);
    _lastTick = elapsed;

    final a = stepSpring(
      _fill,
      widget.checked ? 1.0 : 0.0,
      const SpringConfig(18.0, 1.0),
      dt,
    );
    final b = stepSpring(
      _press,
      _pressed ? 1.0 : 0.0,
      GlassSprings.press,
      dt,
    );

    if (!a && !b && !_pressed) _ticker.stop();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final accent = widget.color ?? tokens.accent;
    final box = _boxSize;
    final unit = box / _boxUnits;
    final radiusUnits =
        widget.shape == GlassCheckboxShape.circle ? _boxUnits * 0.5 : 30.0;

    final p = _press.x.clamp(-0.12, 1.15);
    final pc = _press.x.clamp(0.0, 1.0);
    final k = (_boxUnits * _cap * widget.swell) / 120.0;
    final hx = lerpDoubleVal(
      _boxUnits * _cap * 0.5,
      _boxUnits * _cap * widget.swell * 0.5,
      p,
    );
    final hy = hx;
    final r = radiusUnits * (hy / (_boxUnits * 0.5));
    final bevel = math.max(lerpDoubleVal(_boxUnits * _cap * 0.42, 62.0 * k, pc), 2.0);
    final maxRefract = 37.0 * k;

    final lensFrame = GlassLensFrame(
      center: Offset(box * 0.5, box * 0.5),
      halfSize: Size(hx, hy),
      unit: unit,
      corners: [r, r, r, r],
      bevel: bevel,
      refract: lerpDoubleVal(maxRefract * _restBend, maxRefract, pc),
      mag: 0.0,
      disp: 0.12,
      frost: 0.0,
      frostBlur: 0.35,
      rim: 0.55,
      caustic: 0.08,
      inner: 0.1,
      topRefl: 0.3,
      strength: 1.0,
      color: const Color(0xFFFFFFFF),
      surface: tokens.surface,
      shadowAmount: 0.12 * lerpDoubleVal(0.55, 1.0, pc),
      shadowSoft: 34.0 * k * lerpDoubleVal(0.6, 1.0, pc),
      shadowOffset: 22.0 * k * lerpDoubleVal(0.5, 1.0, pc),
    );

    final control = Listener(
      onPointerDown: widget.disabled
          ? null
          : (_) {
              _pressed = true;
              _wake();
            },
      onPointerUp: (_) {
        _pressed = false;
        _wake();
      },
      onPointerCancel: (_) {
        _pressed = false;
        _wake();
      },
      child: GestureDetector(
        onTap: widget.disabled ? null : () => widget.onChanged(!widget.checked),
        child: SizedBox(
          width: box,
          height: box,
          child: GlassLensSurface(
            frame: lensFrame,
            padding: const EdgeInsets.all(14),
            child: CustomPaint(
              size: Size.square(box),
              painter: _CheckboxWellPainter(
                progress: _fill.x.clamp(0.0, 1.0),
                wellColor: tokens.well,
                accentColor: accent,
                radius: (radiusUnits / _boxUnits) * box,
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.label == null && widget.description == null) {
      return Opacity(opacity: widget.disabled ? 0.45 : 1.0, child: control);
    }

    return Opacity(
      opacity: widget.disabled ? 0.45 : 1.0,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.disabled ? null : () => widget.onChanged(!widget.checked),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            control,
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.label != null)
                  Text(
                    widget.label!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: tokens.text,
                    ),
                  ),
                if (widget.description != null)
                  Text(
                    widget.description!,
                    style: TextStyle(fontSize: 12, color: tokens.textMuted),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckboxWellPainter extends CustomPainter {
  const _CheckboxWellPainter({
    required this.progress,
    required this.wellColor,
    required this.accentColor,
    required this.radius,
  });

  final double progress;
  final Color wellColor;
  final Color accentColor;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawRRect(rr, Paint()..color = wellColor);

    if (progress <= 0.01) return;
    canvas.drawRRect(
      rr,
      Paint()..color = accentColor.withValues(alpha: progress),
    );

    if (progress <= 0.05) return;
    final b = size.width;
    final cx = b * 0.5;
    final cy = b * 0.5;
    final path = Path()
      ..moveTo(cx - 0.27 * b, cy + 0.02 * b)
      ..lineTo(cx - 0.08 * b, cy + 0.20 * b)
      ..lineTo(cx + 0.29 * b, cy - 0.20 * b);
    final metric = path.computeMetrics().first;
    final drawn = metric.extractPath(0.0, metric.length * progress);
    canvas.drawPath(
      drawn,
      Paint()
        ..color = Colors.white.withValues(alpha: progress)
        ..style = PaintingStyle.stroke
        ..strokeWidth = b * 0.13
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CheckboxWellPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.accentColor != accentColor;
}

/// Companion radio group using the same overhanging clear liquid glass cap
/// over a recessed circle.
class GlassRadioGroup<T> extends StatelessWidget {
  const GlassRadioGroup({
    required this.options,
    required this.value,
    required this.onChanged,
    this.size = GlassCheckboxSize.md,
    this.color,
    super.key,
  });

  final List<({T value, String label, String? description})> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final GlassCheckboxSize size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          GlassCheckbox(
            checked: options[i].value == value,
            onChanged: (_) => onChanged(options[i].value),
            label: options[i].label,
            description: options[i].description,
            color: color,
            shape: GlassCheckboxShape.circle,
            size: size,
          ),
        ],
      ],
    );
  }
}
