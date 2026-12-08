import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../engine/glass_shaders.dart';

/// Origin direction for [GlassSweepTransition] / `sweepPage`.
enum GlassSweepFrom { top, bottom, left, right, center }

/// 21. **Turn** — Wraps a subtree to support `gatherPage` (pinching the page
/// inward with an outward ripple using `liquid_glass_gather.frag`) and
/// `sweepPage` (a distortion wave of color crossing the screen using
/// `liquid_glass_wave.frag`).
class GlassGatherScope extends StatefulWidget {
  const GlassGatherScope({required this.child, super.key});

  final Widget child;

  static GlassGatherScopeState? maybeOf(BuildContext context) {
    return context.findAncestorStateOfType<GlassGatherScopeState>();
  }

  @override
  State<GlassGatherScope> createState() => GlassGatherScopeState();
}

class GlassGatherScopeState extends State<GlassGatherScope>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  ui.FragmentShader? _gatherShader;
  ui.FragmentShader? _waveShader;

  bool _gathering = false;
  double _gatherTime = 0.0;
  Offset _gatherPoint = Offset.zero;

  bool _sweeping = false;
  double _sweepTime = 0.0;
  GlassSweepFrom _sweepFrom = GlassSweepFrom.top;
  Offset _sweepOrigin = Offset.zero;
  List<Color> _sweepColors = const [
    Color(0xFF18C8FF),
    Color(0xFF2F6BFF),
    Color(0xFF5B3DFF),
    Color(0xFF19E0C4),
  ];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    GlassShaders.ensureLoaded().then((_) {
      if (!mounted) return;
      setState(() {
        _gatherShader = GlassShaders.gatherProgram?.fragmentShader();
        _waveShader = GlassShaders.waveProgram?.fragmentShader();
      });
    });
  }

  @override
  void dispose() {
    _gatherShader?.dispose();
    _waveShader?.dispose();
    _ticker.dispose();
    super.dispose();
  }

  /// Plays the page-lean + ripple gather effect around [globalPoint].
  void gatherAt(Offset globalPoint) {
    _gatherPoint = globalPoint;
    _gatherTime = 0.0;
    _gathering = true;
    _wake();
  }

  /// Plays the full-screen distortion wave sweep across the scope, invoking
  /// [onReveal] as the wave crest crosses the screen.
  Future<void> sweep({
    GlassSweepFrom from = GlassSweepFrom.top,
    Offset? origin,
    List<Color>? colors,
    VoidCallback? onReveal,
  }) async {
    _sweepFrom = from;
    _sweepOrigin = origin ?? Offset.zero;
    if (colors != null && colors.length >= 4) {
      _sweepColors = colors;
    }
    _sweepTime = 0.0;
    _sweeping = true;
    _wake();
    await Future<void>.delayed(const Duration(milliseconds: 280));
    onReveal?.call();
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

    var active = false;
    if (_gathering) {
      _gatherTime += dt;
      if (_gatherTime > 1.35) {
        _gathering = false;
      } else {
        active = true;
      }
    }
    if (_sweeping) {
      _sweepTime += dt;
      if (_sweepTime > 1.25) {
        _sweeping = false;
      } else {
        active = true;
      }
    }
    if (!active) _ticker.stop();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;

    Widget content = widget.child;

    if (_gathering &&
        _gatherShader != null &&
        GlassShaders.isShaderFilterSupported) {
      content = BackdropFilter(
        filter: _buildGatherFilter(size, dpr),
        child: content,
      );
    }

    if (_sweeping) {
      if (_waveShader != null && GlassShaders.isShaderFilterSupported) {
        content = Stack(
          children: [
            content,
            Positioned.fill(
              child: IgnorePointer(
                child: BackdropFilter(
                  filter: _buildWaveFilter(size, dpr),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ],
        );
      } else {
        content = Stack(
          children: [
            content,
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _FallbackWavePainter(
                    progress: (_sweepTime / 1.25).clamp(0.0, 1.0),
                    from: _sweepFrom,
                    colors: _sweepColors,
                  ),
                ),
              ),
            ),
          ],
        );
      }
    }

    return content;
  }

  ui.ImageFilter _buildGatherFilter(Size size, double dpr) {
    final s = _gatherShader!;
    const span = 420.0;
    const reach = span * 1.15;
    final inP = (_gatherTime / 0.36).clamp(0.0, 1.0);
    final outP = ((_gatherTime - 0.36) / 0.22).clamp(0.0, 1.0);
    final gatherAmt = _gatherTime < 0.36
        ? Curves.easeOut.transform(inP)
        : (1.0 - outP) * (1.0 - outP);
    final ringP = ((_gatherTime - 0.25) / 1.0).clamp(0.0, 1.0);
    final ringStrength = _gatherTime > 0.25 ? math.pow(1.0 - ringP, 1.2).toDouble() : 0.0;
    final front = (0.08 + 0.92 * (1.0 - math.pow(1.0 - ringP, 2.4))) * reach;

    s.setFloat(2, _gatherPoint.dx * dpr);
    s.setFloat(3, _gatherPoint.dy * dpr);
    s.setFloat(4, span * dpr);
    s.setFloat(5, reach * dpr);

    s.setFloat(6, gatherAmt);
    s.setFloat(7, gatherAmt);
    s.setFloat(8, front * dpr);
    s.setFloat(9, (reach / math.sqrt(28.0)) * dpr);

    s.setFloat(10, ringStrength);
    s.setFloat(11, 1.0);
    s.setFloat(12, dpr);
    s.setFloat(13, 2.0 * dpr);

    s.setFloat(14, 24.0 * dpr);
    s.setFloat(15, 22.0 * dpr);
    s.setFloat(16, 8.0 * dpr);
    s.setFloat(17, 14.0 * dpr);

    s.setFloat(18, 0.16);
    s.setFloat(19, 0.45);
    s.setFloat(20, 0.0);
    s.setFloat(21, 0.0);

    s.setFloat(22, 0.0);
    s.setFloat(23, 0.0);
    s.setFloat(24, 0.0);
    s.setFloat(25, 0.0);

    return ui.ImageFilter.shader(s);
  }

  ui.ImageFilter _buildWaveFilter(Size size, double dpr) {
    final s = _waveShader!;
    final p = (_sweepTime / 1.25).clamp(0.0, 1.0);
    final eased = 1.0 - math.pow(1.0 - p, 2.2);
    final maxDim = math.max(size.width, size.height);
    final diag = math.sqrt(size.width * size.width + size.height * size.height);

    final isCenter = _sweepFrom == GlassSweepFrom.center;
    final origin = switch (_sweepFrom) {
      GlassSweepFrom.top => Offset(size.width * 0.5, 0),
      GlassSweepFrom.bottom => Offset(size.width * 0.5, size.height),
      GlassSweepFrom.left => Offset(0, size.height * 0.5),
      GlassSweepFrom.right => Offset(size.width, size.height * 0.5),
      GlassSweepFrom.center => _sweepOrigin == Offset.zero
          ? Offset(size.width * 0.5, size.height * 0.5)
          : _sweepOrigin,
    };
    final angle = switch (_sweepFrom) {
      GlassSweepFrom.top => 0.0,
      GlassSweepFrom.bottom => math.pi,
      GlassSweepFrom.left => -math.pi * 0.5,
      GlassSweepFrom.right => math.pi * 0.5,
      GlassSweepFrom.center => 0.0,
    };
    final radius = (isCenter ? diag : maxDim * 1.15) * eased;
    final strength = math.sin(p * math.pi).clamp(0.0, 1.0);

    // u_frontPos (2..5)
    s.setFloat(2, origin.dx * dpr);
    s.setFloat(3, origin.dy * dpr);
    s.setFloat(4, (isCenter ? 0.0 : maxDim * 0.5) * dpr);
    s.setFloat(5, radius * dpr);

    // u_frontShape (6..9)
    s.setFloat(6, 1.0);
    s.setFloat(7, _sweepTime);
    s.setFloat(8, 18.0 * dpr);
    s.setFloat(9, angle);

    // u_frontFlags (10..13)
    s.setFloat(10, isCenter ? 1.0 : 0.0);
    s.setFloat(11, 26.0 * strength * dpr);
    s.setFloat(12, 72.0 * dpr);
    s.setFloat(13, 1.0);

    // u_band (14..17)
    s.setFloat(14, 10.0 * strength * dpr);
    s.setFloat(15, 28.0 * dpr);
    s.setFloat(16, 140.0 * dpr);
    s.setFloat(17, strength);

    // u_rim (18..21)
    s.setFloat(18, 12.0 * dpr);
    s.setFloat(19, 10.0 * dpr);
    s.setFloat(20, 0.5);
    s.setFloat(21, dpr);

    // u_pal0..3 (22..37)
    for (var i = 0; i < 4; i++) {
      final c = _sweepColors[i % _sweepColors.length];
      s.setFloat(22 + i * 4, c.r);
      s.setFloat(23 + i * 4, c.g);
      s.setFloat(24 + i * 4, c.b);
      s.setFloat(25 + i * 4, 1.0);
    }

    // u_aheadBehind (38..41)
    s.setFloat(38, 1.0);
    s.setFloat(39, 1.0);
    s.setFloat(40, p);
    s.setFloat(41, 0.0);

    return ui.ImageFilter.shader(s);
  }
}

class _FallbackWavePainter extends CustomPainter {
  const _FallbackWavePainter({
    required this.progress,
    required this.from,
    required this.colors,
  });

  final double progress;
  final GlassSweepFrom from;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final strength = math.sin(progress * math.pi).clamp(0.0, 1.0);
    if (strength <= 0.01) return;
    final y = size.height * progress;
    final rect = Rect.fromLTWH(0, y - 80, size.width, 160);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          [
            colors[0].withValues(alpha: 0.0),
            colors[1].withValues(alpha: 0.45 * strength),
            colors[2].withValues(alpha: 0.55 * strength),
            colors[3].withValues(alpha: 0.0),
          ],
          const [0.0, 0.35, 0.7, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _FallbackWavePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
