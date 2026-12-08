import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../engine/glass_lens_renderer.dart';
import '../engine/glass_optics.dart';
import '../engine/spring.dart';

/// Size presets for [GlassSwitch].
enum GlassSwitchSize { sm, md, lg }

/// 08. **Flip** — An iOS 26 Liquid Glass switch (`60x137` proportions) whose
/// frosted white knob swells into clear refracting glass as it crosses the
/// track, supporting tap, drag, and flick gestures.
class GlassSwitch extends StatefulWidget {
  const GlassSwitch({
    required this.value,
    required this.onChanged,
    this.label,
    this.description,
    this.color,
    this.size = GlassSwitchSize.md,
    this.disabled = false,
    this.lensScale = 1.55,
    this.refraction = 26.0,
    this.knobBounce = 0.3,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? label;
  final String? description;
  final Color? color;
  final GlassSwitchSize size;
  final bool disabled;
  final double lensScale;
  final double refraction;
  final double knobBounce;

  @override
  State<GlassSwitch> createState() => _GlassSwitchState();
}

class _GlassSwitchState extends State<GlassSwitch>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  final _pos = GlassSpring();
  final _press = GlassSpring();

  bool _pressed = false;
  double? _dragPos;
  double _dragStartX = 0.0;
  double _dragStartPos = 0.0;
  bool _moved = false;
  final List<({double x, int tMs})> _trail = [];

  // Design units matching Switch.tsx
  static const _trackW = 137.0;
  static const _trackH = 60.0;
  static const _knobW = 81.0;
  static const _knobH = 51.0;
  static const _pad = (_trackH - _knobH) * 0.5;
  static const _travel = _trackW - _knobW - _pad * 2;

  double get _height => switch (widget.size) {
        GlassSwitchSize.sm => 22.0,
        GlassSwitchSize.md => 28.0,
        GlassSwitchSize.lg => 36.0,
      };

  @override
  void initState() {
    super.initState();
    _pos.reset(widget.value ? 1.0 : 0.0);
    _ticker = createTicker(_onTick);
  }

  @override
  void didUpdateWidget(covariant GlassSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _wake();
    }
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

    final target = _dragPos ?? (widget.value ? 1.0 : 0.0);
    final travelling = _dragPos == null && (_pos.x - target).abs() > 0.08;
    final a = _dragPos != null
        ? stepSpring(_pos, target, const SpringConfig(40.0, 1.0), dt)
        : stepSpring(
            _pos,
            target,
            SpringConfig(15.0, (1.0 - widget.knobBounce).clamp(0.1, 1.0)),
            dt,
          );
    final b = stepSpring(
      _press,
      (_pressed || travelling) ? 1.0 : 0.0,
      GlassSprings.press,
      dt,
    );

    if (!a && !b && !_pressed && _dragPos == null) {
      _ticker.stop();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final accent = widget.color ?? tokens.accent;
    final unit = _height / _trackH;
    final w = _trackW * unit;
    final h = _height;

    final p = _press.x.clamp(-0.12, 1.15);
    final pc = _press.x.clamp(0.0, 1.0);
    final frost = 1.0 - pc;
    final clear = 1.0 - frost;
    final k = (_knobH * widget.lensScale) / 120.0;

    final hx = lerpDoubleVal(_knobW * 0.5, _knobW * widget.lensScale * 0.5, p);
    final hy = lerpDoubleVal(_knobH * 0.5, _knobH * widget.lensScale * 0.5, p);
    final radius = math.min(hx, hy) - 0.5;
    final bevel = math.max(lerpDoubleVal(_knobH * 0.42, 62.0 * k, pc), 2.0);
    final centerX = (_pad + _knobW * 0.5 + _pos.x * _travel) * unit;

    final lensFrame = GlassLensFrame(
      center: Offset(centerX, h * 0.5),
      halfSize: Size(hx, hy),
      unit: unit,
      corners: [radius, radius, radius, radius],
      bevel: bevel,
      refract: lerpDoubleVal(6.0 * k, widget.refraction, pc) *
          lerpDoubleVal(0.06, 1.0, clear),
      mag: 0.0,
      disp: 0.12 * clear,
      frost: frost,
      frostBlur: lerpDoubleVal(0.35, 4.0, frost),
      rim: 0.55 * lerpDoubleVal(0.04, 1.0, clear),
      caustic: 0.08 * clear,
      inner: 0.1 * clear,
      topRefl: 0.3 * clear,
      strength: clear,
      color: const Color(0xFFFFFFFF),
      surface: tokens.surface,
      shadowAmount: 0.12 * lerpDoubleVal(0.55, 1.0, pc) * clear,
      shadowSoft: 34.0 * k * lerpDoubleVal(0.6, 1.0, pc),
      shadowOffset: 22.0 * k * lerpDoubleVal(0.5, 1.0, pc),
      frostCenter: const Color(0xFFFFFFFF),
      frostEdgeColor: const Color(0xFFE9EBEF),
      useFrostGradient: true,
    );

    final control = Opacity(
      opacity: widget.disabled ? 0.45 : 1.0,
      child: GestureDetector(
        onTap: widget.disabled
            ? null
            : () {
                widget.onChanged(!widget.value);
              },
        onHorizontalDragStart: widget.disabled
            ? null
            : (d) {
                _pressed = true;
                _moved = false;
                _dragStartX = d.localPosition.dx;
                _dragStartPos = widget.value ? 1.0 : 0.0;
                _trail
                  ..clear()
                  ..add((
                    x: d.localPosition.dx,
                    tMs: DateTime.now().millisecondsSinceEpoch,
                  ));
                _wake();
              },
        onHorizontalDragUpdate: widget.disabled
            ? null
            : (d) {
                final dx = d.localPosition.dx - _dragStartX;
                if (dx.abs() >= 3) _moved = true;
                if (_moved) {
                  _dragPos = (_dragStartPos + dx / (_travel * unit)).clamp(0.0, 1.0);
                }
                final now = DateTime.now().millisecondsSinceEpoch;
                _trail.add((x: d.localPosition.dx, tMs: now));
                while (_trail.length > 2 && now - _trail.first.tMs > 80) {
                  _trail.removeAt(0);
                }
                _wake();
              },
        onHorizontalDragEnd: (_) {
          _pressed = false;
          if (_moved) {
            var next = (_dragPos ?? _pos.x) >= 0.5;
            if (_trail.length >= 2) {
              final dtMs = math.max(1, _trail.last.tMs - _trail.first.tMs);
              final speed = (_trail.last.x - _trail.first.x) / dtMs;
              if (speed.abs() >= 0.11) next = speed > 0;
            }
            _dragPos = null;
            if (next != widget.value) {
              widget.onChanged(next);
            }
          } else {
            _dragPos = null;
          }
          _wake();
        },
        onHorizontalDragCancel: () {
          _pressed = false;
          _dragPos = null;
          _wake();
        },
        child: SizedBox(
          width: w,
          height: h,
          child: GlassLensSurface(
            frame: lensFrame,
            padding: const EdgeInsets.all(20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: tokens.track),
                    ),
                  ),
                  Positioned.fill(
                    child: Opacity(
                      opacity: _pos.x.clamp(0.0, 1.0),
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: accent),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.label == null && widget.description == null) return control;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.disabled ? null : () => widget.onChanged(!widget.value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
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
    );
  }
}
