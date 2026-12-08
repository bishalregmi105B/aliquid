import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../engine/glass_lens_renderer.dart';
import '../engine/glass_optics.dart';
import '../engine/spring.dart';

/// Lifecycle state of [GlassSlideToConfirm].
enum GlassSlideState { idle, pending, success }

/// Size presets for [GlassSlideToConfirm].
enum GlassSlideSize { sm, md, lg, xl }

/// 05. **Drag** — A slide-to-confirm track whose thumb is a liquid glass lens.
///
/// Features the signature iOS 26 motion choreography:
/// - Shimmering instruction label at rest.
/// - Frosted white resting thumb that swells into clear refracting glass as it
///   is dragged, stretching with velocity and trailing a colored fill bridge.
/// - Rubber-band wall give at the start and squash-on-land bounce on early
///   release; flick velocity detection confirms fast swipes past 50%.
/// - Track collapses smoothly into a ring on pending (`CircularProgressIndicator`)
///   and morphs the chevron stroke into a checkmark on success.
class GlassSlideToConfirm extends StatefulWidget {
  const GlassSlideToConfirm({
    required this.label,
    required this.onConfirm,
    this.onConfirmError,
    this.pendingLabel,
    this.successLabel,
    this.errorLabel,
    this.threshold = 0.9,
    this.resetAfter,
    this.hint = true,
    this.shimmer = true,
    this.icon,
    this.size = GlassSlideSize.md,
    this.fillColor,
    this.fillTextColor = Colors.white,
    this.showFill = true,
    this.disabled = false,
    super.key,
  });

  final String label;
  final FutureOr<void> Function() onConfirm;
  final void Function(Object error)? onConfirmError;
  final String? pendingLabel;
  final String? successLabel;
  final String? errorLabel;
  final double threshold;
  final Duration? resetAfter;
  final bool hint;
  final bool shimmer;
  final Widget? icon;
  final GlassSlideSize size;
  final Color? fillColor;
  final Color fillTextColor;
  final bool showFill;
  final bool disabled;

  @override
  State<GlassSlideToConfirm> createState() => _GlassSlideToConfirmState();
}

class _GlassSlideToConfirmState extends State<GlassSlideToConfirm>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  final GlobalKey _trackKey = GlobalKey();

  GlassSlideState _state = GlassSlideState.idle;
  bool _failed = false;
  Timer? _resetTimer;
  Timer? _hintTimer;

  // Springs matching glass-slide-to-confirm.tsx
  final _pos = GlassSpring(0.0, 0.0); // 0..1 normalized travel
  final _tail = GlassSpring(0.0, 0.0); // trailing fill
  final _press = GlassSpring(0.0, 0.0);
  final _draw = GlassSpring(0.0, 0.0); // 1 = drawn in to circle on pending/success
  final _morph = GlassSpring(0.0, 0.0); // 0 = chevron, 1 = check
  final _dissolve = GlassSpring(0.0, 0.0); // 1 = success disc color
  final _popX = GlassSpring(0.0, 0.0);
  final _popY = GlassSpring(0.0, 0.0);

  bool _dragging = false;
  bool _touched = false;
  double _dragStartLocalX = 0.0;
  double _dragStartFraction = 0.0;
  double _shimmerPhase = 0.0;
  final List<({double x, int tMs})> _trail = [];

  static const _optionUnits = 80.0;
  static const _opticsScale = (_optionUnits * 1.35) / 120.0;

  ({double height, double thumb, double fontSize, double iconSize}) get _m =>
      switch (widget.size) {
        GlassSlideSize.sm => (
            height: 40.0,
            thumb: 32.0,
            fontSize: 13.0,
            iconSize: 16.0,
          ),
        GlassSlideSize.md => (
            height: 48.0,
            thumb: 40.0,
            fontSize: 14.0,
            iconSize: 18.0,
          ),
        GlassSlideSize.lg => (
            height: 56.0,
            thumb: 48.0,
            fontSize: 15.0,
            iconSize: 20.0,
          ),
        GlassSlideSize.xl => (
            height: 96.0,
            thumb: 88.0,
            fontSize: 20.0,
            iconSize: 32.0,
          ),
      };

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
    _scheduleHint();
  }

  void _scheduleHint() {
    _hintTimer?.cancel();
    if (!widget.hint || widget.disabled) return;
    _hintTimer = Timer.periodic(const Duration(milliseconds: 4200), (_) {
      if (!mounted || _touched || _dragging || _state != GlassSlideState.idle) {
        return;
      }
      _pos.v += 0.9;
      _wake();
    });
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    _hintTimer?.cancel();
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

  Future<void> _confirm() async {
    if (_state != GlassSlideState.idle) return;
    setState(() {
      _touched = true;
      _failed = false;
      _state = GlassSlideState.pending;
      _dragging = false;
    });
    _wake();

    try {
      await widget.onConfirm();
      if (!mounted) return;
      _popX.v += 29.0;
      _popY.v += 18.7;
      setState(() => _state = GlassSlideState.success);
      _wake();
      if (widget.resetAfter != null) {
        _resetTimer?.cancel();
        _resetTimer = Timer(widget.resetAfter!, () {
          if (!mounted) return;
          setState(() => _state = GlassSlideState.idle);
          _wake();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _state = GlassSlideState.idle;
          _failed = true;
        });
        _wake();
      }
      widget.onConfirmError?.call(e);
    }
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTick == Duration.zero
        ? 1.0 / 60.0
        : ((elapsed - _lastTick).inMicroseconds / 1e6).clamp(0.001, 0.033);
    _lastTick = elapsed;

    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final runShimmer =
        widget.shimmer && !_failed && !widget.disabled && _state == GlassSlideState.idle && !reduced;
    if (runShimmer) {
      _shimmerPhase = (_shimmerPhase + dt / 2.0) % 1.0;
    }

    var moving = runShimmer;
    if (!_dragging) {
      final posTarget = _state == GlassSlideState.idle ? 0.0 : 1.0;
      final posSpring = _state == GlassSlideState.idle
          ? const SpringConfig(22.0, 0.75)
          : const SpringConfig(18.0, 0.9);
      if (stepSpring(_pos, posTarget, posSpring, dt)) moving = true;
    }

    if (stepSpring(_tail, _pos.x.clamp(0.0, 1.0), const SpringConfig(17.0, 0.8), dt)) {
      moving = true;
    }
    if (stepSpring(
      _press,
      _dragging ? 1.0 : 0.0,
      GlassSprings.press,
      dt,
    )) {
      moving = true;
    }
    final drawTarget = _state == GlassSlideState.idle ? 0.0 : 1.0;
    if (stepSpring(_draw, drawTarget, const SpringConfig(13.4, 1.0), dt)) {
      moving = true;
    }
    final morphTarget = _state == GlassSlideState.success ? 1.0 : 0.0;
    if (stepSpring(_morph, morphTarget, const SpringConfig(20.0, 1.0), dt)) {
      moving = true;
    }
    if (stepSpring(_dissolve, morphTarget, const SpringConfig(40.0, 1.0), dt)) {
      moving = true;
    }
    if (stepSpring(_popX, 0.0, GlassSprings.hoverX, dt)) moving = true;
    if (stepSpring(_popY, 0.0, GlassSprings.hoverY, dt)) moving = true;

    if (!moving && !_dragging) {
      _ticker.stop();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final m = _m;
    final pad = (m.height - m.thumb) * 0.5;
    final accent = widget.fillColor ?? tokens.accent;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.hasBoundedWidth && constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 320.0;
        final travel = math.max(w - m.thumb - pad * 2, 1.0);
        final drawP = _draw.x.clamp(0.0, 1.0);
        final currentWidth = lerpDoubleVal(w, m.height, drawP);

        final thumbFrac = _pos.x.clamp(-0.08, 1.05);
        final thumbCenterX = pad + m.thumb * 0.5 + thumbFrac * travel;
        final drawnCenterX = lerpDoubleVal(
          thumbCenterX,
          currentWidth * 0.5,
          drawP,
        );

        final pc = _press.x.clamp(0.0, 1.0);
        final p = _press.x.clamp(-0.12, 1.15);
        final frost = 1.0 - pc;

        final speedStretch = (_pos.v * 0.03).clamp(-0.15, 0.2);
        final sx = 1.0 + 0.12 * p + speedStretch.abs() + _popX.x * 0.12;
        final sy = 1.0 + 0.12 * p - speedStretch.abs() * 0.45 + _popY.x * 0.12;

        final unit = m.thumb / _optionUnits;
        final to = 1.0 / unit;
        final hx = m.thumb * 0.5 * sx * to;
        final hy = m.thumb * 0.5 * sy * to;
        final bevel = lerpDoubleVal(_optionUnits * 0.42, 62.0 * _opticsScale, pc);

        final fillCol = Color.lerp(
          const Color(0xFFFFFFFF),
          accent,
          _dissolve.x.clamp(0.0, 1.0),
        )!;

        final lensFrame = GlassLensFrame(
          center: Offset(drawnCenterX, m.height * 0.5),
          halfSize: Size(hx, hy),
          unit: unit,
          corners: [hy, hy, hy, hy],
          bevel: bevel.clamp(0.5, math.max(0.5, math.min(hx, hy))),
          refract: lerpDoubleVal(6.0, 37.0, pc) * _opticsScale * lerpDoubleVal(0.06, 1.0, pc),
          mag: 0.12 * pc,
          disp: 0.12 * pc,
          frost: frost,
          frostBlur: lerpDoubleVal(0.35, 4.0, frost),
          rim: 0.55 * lerpDoubleVal(0.04, 1.0, pc),
          caustic: 0.08 * pc,
          inner: 0.1 * pc,
          topRefl: 0.3 * pc,
          strength: pc,
          color: fillCol,
          surface: tokens.surface,
          shadowAmount: 0.12 * lerpDoubleVal(0.55, 1.0, pc),
          shadowSoft: 34.0 * _opticsScale * lerpDoubleVal(0.6, 1.0, pc),
          shadowOffset: 22.0 * _opticsScale * lerpDoubleVal(0.5, 1.0, pc),
          frostCenter: fillCol,
          frostEdgeColor: fillCol.withValues(alpha: 0.93),
          useFrostGradient: true,
        );

        final trackBg = isDark
            ? Colors.white.withValues(alpha: 0.1)
            : Colors.black.withValues(alpha: 0.07);
        final statusLabel = _state == GlassSlideState.pending
            ? widget.pendingLabel
            : (_state == GlassSlideState.success ? widget.successLabel : null);

        final fillEnd = (pad + m.thumb + _tail.x.clamp(0.0, 1.0) * travel)
            .clamp(m.height, w);

        return Opacity(
          opacity: widget.disabled ? 0.45 : 1.0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (statusLabel != null && drawP > 0.35)
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Opacity(
                      opacity: ((drawP - 0.35) / 0.65).clamp(0.0, 1.0),
                      child: Text(
                        statusLabel,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: m.fontSize,
                          fontWeight: FontWeight.w600,
                          color: tokens.text,
                        ),
                      ),
                    ),
                  ),
                ),
              GestureDetector(
                key: _trackKey,
                onHorizontalDragStart: widget.disabled || _state != GlassSlideState.idle
                    ? null
                    : (d) {
                        _touched = true;
                        _dragging = true;
                        _dragStartLocalX = d.localPosition.dx;
                        _dragStartFraction = _pos.x.clamp(0.0, 1.0);
                        _trail
                          ..clear()
                          ..add((
                            x: d.localPosition.dx,
                            tMs: DateTime.now().millisecondsSinceEpoch,
                          ));
                        _wake();
                      },
                onHorizontalDragUpdate: widget.disabled || !_dragging
                    ? null
                    : (d) {
                        final dx = d.localPosition.dx - _dragStartLocalX;
                        final raw = _dragStartFraction + dx / travel;
                        if (raw < 0) {
                          _pos.x = rubberBand(raw * travel, pad * 0.75, 0.55) / travel;
                        } else if (raw > 1.0) {
                          _pos.x = 1.0 +
                              rubberBand((raw - 1.0) * travel, 16.0, 0.55) /
                                  travel;
                        } else {
                          _pos.x = raw;
                        }
                        final now = DateTime.now().millisecondsSinceEpoch;
                        _trail.add((x: d.localPosition.dx, tMs: now));
                        while (_trail.length > 2 && now - _trail.first.tMs > 80) {
                          _trail.removeAt(0);
                        }
                        if (_pos.x >= 0.995) {
                          _confirm();
                        } else {
                          setState(() {});
                        }
                      },
                onHorizontalDragEnd: (_) {
                  if (!_dragging) return;
                  _dragging = false;
                  var flick = false;
                  if (_trail.length >= 2) {
                    final dtMs = math.max(1, _trail.last.tMs - _trail.first.tMs);
                    final speed = (_trail.last.x - _trail.first.x) / dtMs;
                    if (speed >= 0.6 && _pos.x >= 0.5) flick = true;
                  }
                  if (flick || _pos.x >= widget.threshold) {
                    _confirm();
                  } else {
                    _wake();
                  }
                },
                onHorizontalDragCancel: () {
                  _dragging = false;
                  _wake();
                },
                child: SizedBox(
                  width: currentWidth,
                  height: m.height,
                  child: GlassLensSurface(
                    frame: lensFrame,
                    padding: const EdgeInsets.all(20),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: trackBg),
                            ),
                          ),
                          if (widget.showFill && drawP < 0.99 && _tail.x > 0.01)
                            Positioned(
                              left: 0,
                              top: 0,
                              bottom: 0,
                              width: fillEnd,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 1.0 - drawP),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                          if (drawP < 0.7)
                            Opacity(
                              opacity: (1.0 - drawP / 0.7).clamp(0.0, 1.0),
                              child: Padding(
                                padding: EdgeInsets.only(
                                  left: m.height,
                                  right: 16,
                                ),
                                child: _ShimmerText(
                                  text: _failed
                                      ? (widget.errorLabel ?? widget.label)
                                      : widget.label,
                                  phase: _shimmerPhase,
                                  active: widget.shimmer && !_failed,
                                  baseColor: tokens.textMuted,
                                  highlightColor: tokens.text,
                                  fontSize: m.fontSize,
                                ),
                              ),
                            ),
                          Positioned(
                            left: drawnCenterX - m.thumb * 0.5,
                            top: pad,
                            width: m.thumb,
                            height: m.thumb,
                            child: Center(
                              child: _buildThumbMark(
                                m.iconSize,
                                _state == GlassSlideState.success
                                    ? widget.fillTextColor
                                    : (_dragging && widget.showFill
                                        ? widget.fillTextColor
                                        : tokens.text),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildThumbMark(double iconSize, Color color) {
    if (_state == GlassSlideState.pending && _draw.x > 0.6) {
      return SizedBox(
        width: iconSize,
        height: iconSize,
        child: CircularProgressIndicator(
          strokeWidth: 2.3,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      );
    }
    if (widget.icon != null && _state != GlassSlideState.success) {
      return IconTheme.merge(
        data: IconThemeData(size: iconSize, color: color),
        child: widget.icon!,
      );
    }
    return CustomPaint(
      size: Size.square(iconSize),
      painter: _ChevronToCheckPainter(
        morph: _morph.x.clamp(0.0, 1.0),
        color: color,
      ),
    );
  }
}

class _ShimmerText extends StatelessWidget {
  const _ShimmerText({
    required this.text,
    required this.phase,
    required this.active,
    required this.baseColor,
    required this.highlightColor,
    required this.fontSize,
  });

  final String text;
  final double phase;
  final bool active;
  final Color baseColor;
  final Color highlightColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      color: baseColor,
    );
    if (!active) {
      return Text(text, style: style, overflow: TextOverflow.ellipsis);
    }
    final center = -0.35 + phase * 1.7;
    return ShaderMask(
      shaderCallback: (bounds) {
        return LinearGradient(
          colors: [baseColor, highlightColor, baseColor],
          stops: [
            (center - 0.22).clamp(0.0, 1.0),
            center.clamp(0.0, 1.0),
            (center + 0.22).clamp(0.0, 1.0),
          ],
        ).createShader(bounds);
      },
      blendMode: BlendMode.srcIn,
      child: Text(
        text,
        style: style.copyWith(color: Colors.white),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _ChevronToCheckPainter extends CustomPainter {
  const _ChevronToCheckPainter({required this.morph, required this.color});

  final double morph;
  final Color color;

  static const _chevron = [9.5, 5.5, 16.0, 12.0, 9.5, 18.5];
  static const _check = [4.5, 12.75, 10.5, 18.75, 19.5, 5.25];

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    final pts = [
      for (var i = 0; i < 6; i++) lerpDoubleVal(_chevron[i], _check[i], morph),
    ];
    final path = Path()
      ..moveTo(pts[0] * sx, pts[1] * sy)
      ..lineTo(pts[2] * sx, pts[3] * sy)
      ..lineTo(pts[4] * sx, pts[5] * sy);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ChevronToCheckPainter oldDelegate) =>
      oldDelegate.morph != morph || oldDelegate.color != color;
}
