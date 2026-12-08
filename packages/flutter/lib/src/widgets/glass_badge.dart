import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../engine/glass_lens_renderer.dart';
import '../engine/glass_optics.dart';

/// 04. **Flow** — A small tinted glass drop with text flowing continuously
/// through it, bent at the edges by the glass rim.
///
/// Hovering speeds up the marquee flow cleanly; reduced-motion renders static
/// centered text.
class GlassBadge extends StatefulWidget {
  const GlassBadge(
    this.label, {
    this.color,
    this.textColor = Colors.white,
    this.dotColor,
    this.speed = 0.4,
    this.tint = 0.82,
    this.width = 64.0,
    this.height = 22.0,
    super.key,
  });

  final String label;
  final Color? color;
  final Color textColor;
  final Color? dotColor;

  /// Loops per second at rest.
  final double speed;

  /// Opacity of the tint over the backdrop (`0..1`).
  final double tint;
  final double width;
  final double height;

  @override
  State<GlassBadge> createState() => _GlassBadgeState();
}

class _GlassBadgeState extends State<GlassBadge>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final ValueNotifier<double> _offsetNotifier = ValueNotifier<double>(0.0);
  Duration _lastTick = Duration.zero;
  double _rate = 1.0;
  bool _hovered = false;

  static const _hoverSpeed = 3.5;
  static const _hoverAccel = 1.6;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _offsetNotifier.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTick == Duration.zero
        ? 1.0 / 60.0
        : ((elapsed - _lastTick).inMicroseconds / 1e6).clamp(0.001, 0.05);
    _lastTick = elapsed;
    final targetRate = _hovered ? _hoverSpeed : 1.0;
    _rate += (targetRate - _rate) * (_hoverAccel * dt).clamp(0.0, 1.0);
    _offsetNotifier.value =
        (_offsetNotifier.value + dt * widget.speed * _rate) % 1000.0;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final bgCol = widget.color ?? tokens.accent;
    final dot = widget.dotColor ?? widget.textColor;

    const optionUnits = 80.0;
    const opticsScale = (optionUnits * 1.35) / 120.0;
    final unit = widget.height / optionUnits;
    final to = 1.0 / unit;
    final hx = widget.width * 0.5 * to;
    final hy = widget.height * 0.5 * to;

    final frame = GlassLensFrame(
      center: Offset(widget.width * 0.5, widget.height * 0.5),
      halfSize: Size(hx, hy),
      unit: unit,
      corners: [hy, hy, hy, hy],
      bevel: optionUnits * 0.42,
      refract: 22.0 * opticsScale,
      mag: 0.1,
      disp: 0.12,
      frost: widget.tint,
      frostBlur: 1.5,
      color: bgCol,
      surface: tokens.surface,
      shadowAmount: 0.1,
      shadowSoft: 30.0 * opticsScale,
      shadowOffset: 12.0 * opticsScale,
      frostCenter: bgCol,
      frostEdgeColor: bgCol.withValues(alpha: 0.9),
    );

    return RepaintBoundary(
      child: MouseRegion(
        onEnter: (_) => _hovered = true,
        onExit: (_) => _hovered = false,
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(widget.height * 0.5),
                child: CustomPaint(
                  size: Size(widget.width, widget.height),
                  painter: _MarqueeTextPainter(
                    label: widget.label,
                    offsetListenable: _offsetNotifier,
                    textColor: widget.textColor,
                    dotColor: dot,
                    backgroundColor: bgCol.withValues(alpha: widget.tint),
                    reducedMotion: reduced,
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: GlassLensSurface(
                    frame: frame,
                    padding: const EdgeInsets.all(10),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MarqueeTextPainter extends CustomPainter {
  _MarqueeTextPainter({
    required this.label,
    required this.offsetListenable,
    required this.textColor,
    required this.dotColor,
    required this.backgroundColor,
    required this.reducedMotion,
  }) : super(repaint: offsetListenable);

  final String label;
  final ValueNotifier<double> offsetListenable;
  final Color textColor;
  final Color dotColor;
  final Color backgroundColor;
  final bool reducedMotion;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = backgroundColor);
    final offset = reducedMotion ? 0.0 : offsetListenable.value;

    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final midY = (size.height - tp.height) * 0.5;
    if (reducedMotion) {
      tp.paint(canvas, Offset((size.width - tp.width) * 0.5, midY));
      return;
    }

    final span = tp.width + 14.0;
    final start = -((offset % 1.0) * span) - span;
    final dotPaint = Paint()..color = dotColor;
    for (var x = start; x < size.width + span; x += span) {
      tp.paint(canvas, Offset(x + 7.0, midY));
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(x, size.height * 0.5),
          width: 4,
          height: 4,
        ),
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MarqueeTextPainter oldDelegate) =>
      oldDelegate.offsetListenable != offsetListenable ||
      oldDelegate.label != label ||
      oldDelegate.backgroundColor != backgroundColor;
}
