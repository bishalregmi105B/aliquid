import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../engine/glass_lens_renderer.dart';
import '../engine/glass_optics.dart';
import '../engine/spring.dart';

/// Size presets for [GlassRangeSlider].
enum GlassSliderSize { sm, md, lg, xl }

/// 07. **Slide** — A slider whose thumb opens into a wide liquid glass lens
/// that refracts the track and stretches with drag velocity.
class GlassRangeSlider extends StatefulWidget {
  const GlassRangeSlider({
    required this.value,
    required this.onChanged,
    this.min = 0.0,
    this.max = 100.0,
    this.step,
    this.label,
    this.showValue = true,
    this.color,
    this.size = GlassSliderSize.md,
    this.startIcon,
    this.endIcon,
    this.restFrost = 1.0,
    this.refraction = 37.0,
    this.dispersion = 0.12,
    this.rimIntensity = 0.55,
    this.magnification = 0.0,
    this.motionStretch = 3.0,
    this.disabled = false,
    super.key,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final double? step;
  final String? label;
  final bool showValue;
  final Color? color;
  final GlassSliderSize size;
  final Widget? startIcon;
  final Widget? endIcon;
  final double restFrost;
  final double refraction;
  final double dispersion;
  final double rimIntensity;
  final double magnification;
  final double motionStretch;
  final bool disabled;

  @override
  State<GlassRangeSlider> createState() => _GlassRangeSliderState();
}

class _GlassRangeSliderState extends State<GlassRangeSlider>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  final _val = GlassSpring();
  final _press = GlassSpring();
  double _stretch = 0.0;
  bool _pressed = false;
  double _areaW = 240.0;
  double _dragStartX = 0.0;
  double _dragStartFrac = 0.0;

  static const _trackDesignH = 32.0;
  static const _restW = 132.0;
  static const _restH = 68.0;
  static const _lensW = 245.0;
  static const _lensH = 120.0;
  static const _pressLead = 22.0;

  double get _trackHeight => switch (widget.size) {
        GlassSliderSize.sm => 8.0,
        GlassSliderSize.md => 12.0,
        GlassSliderSize.lg => 18.0,
        GlassSliderSize.xl => 26.0,
      };

  double get _fraction => widget.max > widget.min
      ? ((widget.value - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0)
      : 0.0;

  @override
  void initState() {
    super.initState();
    _val.reset(_fraction);
    _ticker = createTicker(_onTick);
  }

  @override
  void didUpdateWidget(covariant GlassRangeSlider oldWidget) {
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

  void _emitFraction(double f) {
    final clamped = f.clamp(0.0, 1.0);
    var next = widget.min + clamped * (widget.max - widget.min);
    if (widget.step != null && widget.step! > 0) {
      next = (next / widget.step!).round() * widget.step!;
    }
    widget.onChanged(next.clamp(widget.min, widget.max));
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTick == Duration.zero
        ? 1.0 / 60.0
        : ((elapsed - _lastTick).inMicroseconds / 1e6).clamp(0.001, 0.033);
    _lastTick = elapsed;

    final unit = _trackHeight / _trackDesignH;
    final length = math.max(_areaW / unit, 1.0);

    final moving = stepSpring(_val, _fraction, const SpringConfig(30.0, 1.0), dt);
    final speed = _val.v * length;
    final targetStretch = (speed * 3e-5 * widget.motionStretch).clamp(-0.04, 0.04);
    _stretch += (targetStretch - _stretch) * math.min(1.0, dt * 18.0);
    if (_stretch.abs() < 1e-4 && !moving) _stretch = 0.0;

    final pressing = stepSpring(
      _press,
      _pressed ? 1.0 : 0.0,
      GlassSprings.press,
      dt,
    );

    if (!moving && !pressing && _stretch == 0.0) {
      _ticker.stop();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final accent = widget.color ?? tokens.accent;
    final unit = _trackHeight / _trackDesignH;
    final areaH = _restH * unit + 8.0;

    return Opacity(
      opacity: widget.disabled ? 0.45 : 1.0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.label != null || widget.showValue)
            Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 4, right: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  if (widget.showValue)
                    Text(
                      '${widget.value.round()}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: tokens.textMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          Row(
            children: [
              if (widget.startIcon != null) ...[
                IconTheme.merge(
                  data: IconThemeData(
                    size: math.max(14.0, _trackHeight + 4.0),
                    color: tokens.textMuted,
                  ),
                  child: widget.startIcon!,
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    _areaW = math.max(constraints.maxWidth, 60.0);
                    final length = _areaW / unit;
                    final p = _press.x.clamp(-0.12, 1.15);
                    final pc = _press.x.clamp(0.0, 1.0);
                    final frost = widget.restFrost * (1.0 - pc);
                    final clear = 1.0 - frost;

                    final hx = lerpDoubleVal(_restW * 0.5, _lensW * 0.5, p);
                    final hy = lerpDoubleVal(_restH * 0.5, _lensH * 0.5, p);
                    final radius = math.min(
                      lerpDoubleVal(_restH * 0.5, 126.0, pc),
                      math.min(hx, hy) - 1.0,
                    );
                    final bevel = math.max(
                      lerpDoubleVal(_restH * 0.42, 62.0, pc),
                      2.0,
                    );
                    final inset = hx * (1.0 - 0.44 * pc);
                    final gx = (_val.x * length - _pressLead * pc)
                        .clamp(inset, math.max(inset, length - inset));

                    final lensFrame = GlassLensFrame(
                      center: Offset(gx * unit, areaH * 0.5),
                      halfSize: Size(hx, hy),
                      unit: unit,
                      corners: [radius, radius, radius, radius],
                      bevel: bevel,
                      stretchX: 1.0 + _stretch.abs(),
                      stretchY: 1.0 - _stretch.abs() * 0.45,
                      shiftX: _stretch * -60.0,
                      refract: lerpDoubleVal(6.0, widget.refraction, pc) *
                          lerpDoubleVal(0.06, 1.0, clear),
                      mag: widget.magnification * pc,
                      disp: widget.dispersion * clear,
                      frost: frost,
                      frostBlur: lerpDoubleVal(0.35, 4.0, frost),
                      rim: widget.rimIntensity * lerpDoubleVal(0.04, 1.0, clear),
                      caustic: 0.08 * clear,
                      inner: 0.1 * clear,
                      topRefl: 0.3 * clear,
                      strength: clear,
                      color: const Color(0xFFFFFFFF),
                      surface: tokens.surface,
                      shadowAmount: 0.12 * lerpDoubleVal(0.55, 1.0, pc) * clear,
                      shadowSoft: 34.0 * lerpDoubleVal(0.6, 1.0, pc),
                      shadowOffset: 22.0 * lerpDoubleVal(0.5, 1.0, pc),
                      frostCenter: const Color(0xFFFFFFFF),
                      frostEdgeColor: const Color(0xFFE9EBEF),
                      useFrostGradient: true,
                    );

                    return Listener(
                      onPointerDown: widget.disabled
                          ? null
                          : (e) {
                              _pressed = true;
                              final frac = (e.localPosition.dx / _areaW).clamp(0.0, 1.0);
                              if ((e.localPosition.dx / unit - gx).abs() > hx + 8) {
                                _dragStartFrac = frac;
                                _emitFraction(frac);
                              } else {
                                _dragStartFrac = _fraction;
                              }
                              _dragStartX = e.localPosition.dx;
                              _wake();
                            },
                      onPointerMove: widget.disabled
                          ? null
                          : (e) {
                              if (!_pressed) return;
                              final dx = e.localPosition.dx - _dragStartX;
                              _emitFraction(_dragStartFrac + dx / _areaW);
                            },
                      onPointerUp: (_) {
                        _pressed = false;
                        _wake();
                      },
                      onPointerCancel: (_) {
                        _pressed = false;
                        _wake();
                      },
                      child: SizedBox(
                        height: areaH,
                        child: GlassLensSurface(
                          frame: lensFrame,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 36,
                          ),
                          child: Center(
                            child: CustomPaint(
                              size: Size(_areaW, _trackHeight),
                              painter: _SliderTrackPainter(
                                fraction: _val.x.clamp(0.0, 1.0),
                                trackColor: tokens.track,
                                accentColor: accent,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (widget.endIcon != null) ...[
                const SizedBox(width: 14),
                IconTheme.merge(
                  data: IconThemeData(
                    size: math.max(14.0, _trackHeight + 4.0),
                    color: tokens.textMuted,
                  ),
                  child: widget.endIcon!,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SliderTrackPainter extends CustomPainter {
  const _SliderTrackPainter({
    required this.fraction,
    required this.trackColor,
    required this.accentColor,
  });

  final double fraction;
  final Color trackColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.height * 0.5);
    final trackRect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(trackRect, r),
      Paint()..color = trackColor,
    );

    final fillEnd = (size.width * fraction).clamp(0.0, size.width);
    if (fillEnd > 0.5) {
      final w = math.max(size.height, fillEnd);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, w, size.height),
          r,
        ),
        Paint()..color = accentColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SliderTrackPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.accentColor != accentColor;
}
