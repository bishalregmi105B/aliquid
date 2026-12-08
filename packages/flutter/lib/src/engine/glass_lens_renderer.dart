import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'glass_optics.dart';
import 'glass_shaders.dart';

/// Renders a [GlassLensFrame] behind [child] using Impeller's live
/// `BackdropFilter(ImageFilter.shader)` when supported, and falls back to
/// `BackdropFilter(ImageFilter.blur)` + `CustomPaint` on Skia/Web or before
/// shaders finish loading.
class GlassLensSurface extends StatefulWidget {
  const GlassLensSurface({
    required this.frame,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.enabled = true,
    super.key,
  });

  final GlassLensFrame frame;
  final Widget child;

  /// Extra margin around the widget box where drop shadow, halo glow, and
  /// separated droplets can draw without being clipped.
  final EdgeInsets padding;

  /// When `false`, renders [child] without glass shader overhead.
  final bool enabled;

  @override
  State<GlassLensSurface> createState() => _GlassLensSurfaceState();
}

class _GlassLensSurfaceState extends State<GlassLensSurface> {
  ui.FragmentShader? _shader;
  bool _loadingTriggered = false;

  @override
  void initState() {
    super.initState();
    _initShader();
  }

  void _initShader() {
    if (!GlassShaders.isShaderFilterSupported) return;
    final prog = GlassShaders.lensProgram;
    if (prog != null) {
      _shader = prog.fragmentShader();
      return;
    }
    if (!_loadingTriggered) {
      _loadingTriggered = true;
      GlassShaders.ensureLoaded().then((_) {
        if (!mounted) return;
        final loaded = GlassShaders.lensProgram;
        if (loaded != null) {
          setState(() {
            _shader = loaded.fragmentShader();
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    final nested = _GlassNestingScope.isNested(context);
    final shader = _shader;

    if (!nested && shader != null && GlassShaders.isShaderFilterSupported) {
      return _GlassNestingScope(
        child: _ImpellerGlassLensBox(
          shader: shader,
          frame: widget.frame,
          dpr: dpr,
          padding: widget.padding,
          child: widget.child,
        ),
      );
    }

    // Skia / Web / pre-load / nested inside another glass surface:
    // BackdropFilter blur (top-level only) + CustomPainter
    return _FallbackGlassSurface(
      frame: widget.frame,
      padding: widget.padding,
      allowBlur: !nested,
      child: widget.child,
    );
  }
}

class _GlassNestingScope extends InheritedWidget {
  const _GlassNestingScope({required super.child});

  static bool isNested(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_GlassNestingScope>() !=
        null;
  }

  @override
  bool updateShouldNotify(covariant _GlassNestingScope oldWidget) => false;
}

class _ImpellerGlassLensBox extends SingleChildRenderObjectWidget {
  const _ImpellerGlassLensBox({
    required this.shader,
    required this.frame,
    required this.dpr,
    required this.padding,
    required super.child,
  });

  final ui.FragmentShader shader;
  final GlassLensFrame frame;
  final double dpr;
  final EdgeInsets padding;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderImpellerGlassLens(
      shader: shader,
      frame: frame,
      dpr: dpr,
      padding: padding,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderImpellerGlassLens renderObject,
  ) {
    renderObject
      ..shader = shader
      ..frame = frame
      ..dpr = dpr
      ..padding = padding;
  }
}

class _ImpellerGlassBackdropLayer extends ContainerLayer {
  _RenderImpellerGlassLens? renderObject;

  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) {
    final ro = renderObject;
    if (ro == null || !ro.attached || !ro.hasSize) return;
    ro.packUniforms();
    engineLayer = builder.pushBackdropFilter(
      ro.imageFilter,
      oldLayer: engineLayer as ui.BackdropFilterEngineLayer?,
    );
    addChildrenToScene(builder);
    builder.pop();
  }
}

class _RenderImpellerGlassLens extends RenderProxyBox {
  _RenderImpellerGlassLens({
    required ui.FragmentShader shader,
    required GlassLensFrame frame,
    required double dpr,
    required EdgeInsets padding,
  })  : _shader = shader,
        _frame = frame,
        _dpr = dpr,
        _padding = padding;

  ui.FragmentShader _shader;
  set shader(ui.FragmentShader value) {
    if (identical(_shader, value)) return;
    _shader = value;
    _hasPacked = false;
    _frameDirty = true;
    markNeedsPaint();
  }

  GlassLensFrame _frame;
  set frame(GlassLensFrame value) {
    _frame = value;
    _frameDirty = true;
    markNeedsPaint();
  }

  double _dpr;
  set dpr(double value) {
    if (_dpr == value) return;
    _dpr = value;
    _frameDirty = true;
    markNeedsPaint();
  }

  EdgeInsets _padding;
  set padding(EdgeInsets value) {
    if (_padding == value) return;
    _padding = value;
    markNeedsPaint();
  }

  bool _hasPacked = false;
  bool _frameDirty = true;
  double _lastOriginX = double.nan;
  double _lastOriginY = double.nan;
  double _lastSx = double.nan;
  double _lastSy = double.nan;
  double _lastDpr = double.nan;
  GlassLensFrame? _lastFrame;

  late ui.ImageFilter _imageFilter = ui.ImageFilter.shader(_shader);
  ui.ImageFilter get imageFilter => _imageFilter;

  final LayerHandle<_ImpellerGlassBackdropLayer> _backdropHandle =
      LayerHandle<_ImpellerGlassBackdropLayer>();

  @override
  void dispose() {
    _backdropHandle.layer?.renderObject = null;
    _backdropHandle.layer = null;
    super.dispose();
  }

  void packUniforms() {
    final f = _frame;
    final transform = getTransformTo(null);
    final origin = MatrixUtils.transformPoint(transform, Offset.zero);
    final sx = transform.storage[0].abs().clamp(0.25, 4.0);
    final sy = transform.storage[5].abs().clamp(0.25, 4.0);
    final sameOrigin = (origin.dx - _lastOriginX).abs() < 0.05 &&
        (origin.dy - _lastOriginY).abs() < 0.05;
    final sameScale = (sx - _lastSx).abs() < 1e-4 &&
        (sy - _lastSy).abs() < 1e-4 &&
        _dpr == _lastDpr;
    final sameFrame = identical(_lastFrame, f) || (!_frameDirty && _hasPacked);

    if (_hasPacked && sameFrame && sameOrigin && sameScale) {
      return;
    }

    final effDpr = _dpr * sx;
    final physUnit = math.max(f.unit * effDpr, 1e-4);
    final centerPhys = Offset(
      (origin.dx + f.center.dx * sx) * _dpr,
      (origin.dy + f.center.dy * sy) * _dpr,
    );

    final s = _shader;
    // Fast-path when scrolling static glass elements: update only center coords.
    if (_hasPacked && !_frameDirty && sameScale && identical(_lastFrame, f)) {
      s.setFloat(2, centerPhys.dx);
      s.setFloat(3, centerPhys.dy);
      _lastOriginX = origin.dx;
      _lastOriginY = origin.dy;
      _imageFilter = ui.ImageFilter.shader(_shader);
      return;
    }

    _hasPacked = true;
    _frameDirty = false;
    _lastOriginX = origin.dx;
    _lastOriginY = origin.dy;
    _lastSx = sx;
    _lastSy = sy;
    _lastDpr = _dpr;
    _lastFrame = f;

    // Indices 0..1 are u_size (auto-populated by ImageFilter.shader)
    // u_geom (2..5)
    s.setFloat(2, centerPhys.dx);
    s.setFloat(3, centerPhys.dy);
    s.setFloat(4, math.max(f.halfSize.width, 0.5));
    s.setFloat(5, math.max(f.halfSize.height, 0.5));

    // u_scale (6..9)
    s.setFloat(6, physUnit);
    s.setFloat(7, effDpr);
    s.setFloat(8, math.max(f.bevel, 1.0));
    s.setFloat(9, f.band);

    // u_corners (10..13)
    final c = f.corners;
    final maxR = math.max(0.0, math.min(f.halfSize.width, f.halfSize.height) - 0.5);
    s.setFloat(10, c.isNotEmpty ? c[0].clamp(0.0, maxR) : maxR);
    s.setFloat(11, c.length > 1 ? c[1].clamp(0.0, maxR) : maxR);
    s.setFloat(12, c.length > 2 ? c[2].clamp(0.0, maxR) : maxR);
    s.setFloat(13, c.length > 3 ? c[3].clamp(0.0, maxR) : maxR);

    // u_stretch (14..17)
    s.setFloat(14, f.stretchX);
    s.setFloat(15, f.stretchY);
    s.setFloat(16, f.bodyX);
    s.setFloat(17, f.shiftX);

    // u_drop (18..21)
    s.setFloat(18, f.dropletX);
    s.setFloat(19, f.dropletR);
    s.setFloat(20, math.max(f.dropletK, 1e-3));
    s.setFloat(21, f.chainDroplets.length.clamp(0, 4).toDouble());

    // u_dropsX (22..25) & u_dropsR (26..29)
    for (var i = 0; i < 4; i++) {
      final has = i < f.chainDroplets.length;
      s.setFloat(22 + i, has ? f.chainDroplets[i].x : 0.0);
      s.setFloat(26 + i, has ? f.chainDroplets[i].r : 0.0);
    }

    // u_blob (30..33)
    final blob = f.blobRect;
    s.setFloat(30, blob?.center.dx ?? 0.0);
    s.setFloat(31, blob?.center.dy ?? 0.0);
    s.setFloat(32, blob != null ? blob.width * 0.5 : 0.0);
    s.setFloat(33, blob != null ? blob.height * 0.5 : 0.0);

    // u_blobOpt (34..37)
    s.setFloat(34, f.blobRadius);
    s.setFloat(35, f.blobK);
    s.setFloat(36, f.blobNeckX);
    s.setFloat(37, f.blobNeckW);

    // u_blobMat (38..41)
    s.setFloat(38, f.blobFrostCover);
    s.setFloat(39, f.blobFrostBlur);
    s.setFloat(40, f.blobBendCurve);
    s.setFloat(41, f.blobEdgeBand);

    // u_blobLook (42..45)
    s.setFloat(42, f.blobColor.r);
    s.setFloat(43, f.blobColor.g);
    s.setFloat(44, f.blobColor.b);
    s.setFloat(45, f.blobOwnMaterial ? 1.0 : 0.0);

    // u_opticsA (46..49)
    s.setFloat(46, f.refract);
    s.setFloat(47, f.mag);
    s.setFloat(48, f.disp);
    s.setFloat(49, f.frost);

    // u_opticsB (50..53)
    s.setFloat(50, f.frostBlur);
    s.setFloat(51, f.frostMix);
    s.setFloat(52, f.frostEdge);
    s.setFloat(53, f.saturation);

    // u_opticsC (54..57)
    s.setFloat(54, f.bendCurve);
    s.setFloat(55, f.edgeBand);
    s.setFloat(56, f.radial);
    s.setFloat(57, f.bezelShine);

    // u_bezel (58..61)
    s.setFloat(58, f.bezelDepth);
    s.setFloat(59, f.bezelBend);
    s.setFloat(60, f.bezelZoom);
    s.setFloat(61, f.bezelSplit);

    // u_lightA (62..65)
    s.setFloat(62, f.rim);
    s.setFloat(63, f.rimWidth);
    s.setFloat(64, f.fresnel);
    s.setFloat(65, f.inner);

    // u_lightB (66..69)
    s.setFloat(66, f.topRefl);
    s.setFloat(67, f.topBase);
    s.setFloat(68, f.caustic);
    s.setFloat(69, f.strength);

    // u_lightDir (70..73)
    s.setFloat(70, f.lightDir.dx);
    s.setFloat(71, f.lightDir.dy);
    s.setFloat(72, f.lightMix);
    s.setFloat(73, f.textured ? 1.0 : 0.0);

    // u_color (74..77)
    s.setFloat(74, f.color.r);
    s.setFloat(75, f.color.g);
    s.setFloat(76, f.color.b);
    s.setFloat(77, f.textured ? (f.useFrostGradient ? 1.0 : 0.0) : f.edgeClear);

    // u_surface (78..81)
    s.setFloat(78, f.surface.r);
    s.setFloat(79, f.surface.g);
    s.setFloat(80, f.surface.b);
    s.setFloat(81, f.shadowAmount);

    // u_border (82..85)
    s.setFloat(82, f.border.r);
    s.setFloat(83, f.border.g);
    s.setFloat(84, f.border.b);
    s.setFloat(85, f.borderAlpha);

    // u_outline (86..89)
    s.setFloat(86, f.outline.r);
    s.setFloat(87, f.outline.g);
    s.setFloat(88, f.outline.b);
    s.setFloat(89, f.outlineAlpha);

    // u_lineShadow (90..93)
    s.setFloat(90, f.borderWidth);
    s.setFloat(91, f.outlineWidth);
    s.setFloat(92, f.shadowSoft);
    s.setFloat(93, f.shadowOffset);

    // u_glow (94..97)
    s.setFloat(94, f.glowCenter.dx);
    s.setFloat(95, f.glowCenter.dy);
    s.setFloat(96, f.glowRadius);
    s.setFloat(97, f.glowAmount);

    // u_pointerLight (98..101)
    s.setFloat(98, f.pointerLightCenter.dx);
    s.setFloat(99, f.pointerLightCenter.dy);
    s.setFloat(100, f.pointerLightRadius);
    s.setFloat(101, f.pointerLightStrength);

    // u_frostCenter (102..105)
    s.setFloat(102, f.frostCenter.r);
    s.setFloat(103, f.frostCenter.g);
    s.setFloat(104, f.frostCenter.b);
    s.setFloat(105, f.glowBlob);

    // u_frostEdgeCol (106..109)
    s.setFloat(106, f.frostEdgeColor.r);
    s.setFloat(107, f.frostEdgeColor.g);
    s.setFloat(108, f.frostEdgeColor.b);
    s.setFloat(
      109,
      f.glowHaloAmount == 0.0
          ? 0.0
          : (f.glowHaloOnBlob ? -f.glowHaloAmount : f.glowHaloAmount),
    );

    // u_near0 (110..113)
    s.setFloat(110, f.nearCenter.dx);
    s.setFloat(111, f.nearCenter.dy);
    s.setFloat(112, f.nearHalfSize.width);
    s.setFloat(113, f.nearHalfSize.height);

    // u_near0Opt (114..117)
    s.setFloat(114, f.nearRadius);
    s.setFloat(115, f.nearK);
    s.setFloat(116, f.hasNear ? 1.0 : 0.0);
    s.setFloat(117, f.shadowFlush ? 1.0 : 0.0);

    _imageFilter = ui.ImageFilter.shader(_shader);
  }

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final bounds = (offset & size);
    final expanded = Rect.fromLTRB(
      bounds.left - _padding.left,
      bounds.top - _padding.top,
      bounds.right + _padding.right,
      bounds.bottom + _padding.bottom,
    );

    context.pushClipRect(
      needsCompositing,
      offset,
      expanded.shift(-offset),
      (context, offset) {
        final layer = _backdropHandle.layer ??= _ImpellerGlassBackdropLayer();
        layer.renderObject = this;
        context.pushLayer(layer, (context, offset) {
          super.paint(context, offset);
        }, offset);
      },
    );
  }
}

/// Fallback glass surface for Skia, Web, and test environments where
/// `ImageFilter.shader` is unavailable. Renders BackdropFilter blur + crisp
/// iOS 26 specular highlights, bevel shading, droplets, and shadows.
class _FallbackGlassSurface extends StatelessWidget {
  const _FallbackGlassSurface({
    required this.frame,
    required this.padding,
    required this.child,
    this.allowBlur = true,
  });

  final GlassLensFrame frame;
  final EdgeInsets padding;
  final Widget child;
  final bool allowBlur;

  @override
  Widget build(BuildContext context) {
    final f = frame;
    final u = f.unit;
    final bodyRRect = RRect.fromRectAndCorners(
      Rect.fromCenter(
        center: f.center + Offset(f.bodyX * u, 0),
        width: f.halfSize.width * 2 * u * f.stretchX,
        height: f.halfSize.height * 2 * u * f.stretchY,
      ),
      topLeft: Radius.circular(f.corners[0] * u),
      topRight: Radius.circular(f.corners[1] * u),
      bottomRight: Radius.circular(f.corners[2] * u),
      bottomLeft: Radius.circular(f.corners[3] * u),
    );

    final blurSigma = f.textured
        ? (f.frostBlur > 0 ? f.frostBlur * u : (f.frost > 0.5 ? 6.0 : 4.0))
        : 0.0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (allowBlur && f.textured && blurSigma > 0.2)
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: bodyRRect.tlRadius,
                  topRight: bodyRRect.trRadius,
                  bottomRight: bodyRRect.brRadius,
                  bottomLeft: bodyRRect.blRadius,
                ),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(
                    sigmaX: blurSigma,
                    sigmaY: blurSigma,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _FallbackGlassPainter(frame: f),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _FallbackGlassPainter extends CustomPainter {
  const _FallbackGlassPainter({required this.frame});

  final GlassLensFrame frame;

  @override
  void paint(Canvas canvas, Size size) {
    final f = frame;
    final u = f.unit;
    final rect = Rect.fromCenter(
      center: f.center + Offset(f.bodyX * u, 0),
      width: f.halfSize.width * 2 * u * f.stretchX,
      height: f.halfSize.height * 2 * u * f.stretchY,
    );
    final rrect = RRect.fromRectAndCorners(
      rect,
      topLeft: Radius.circular(f.corners[0] * u),
      topRight: Radius.circular(f.corners[1] * u),
      bottomRight: Radius.circular(f.corners[2] * u),
      bottomLeft: Radius.circular(f.corners[3] * u),
    );

    final path = Path()..addRRect(rrect);
    if (f.dropletR > 0) {
      path.addOval(
        Rect.fromCircle(
          center: f.center + Offset(f.dropletX * u, 0),
          radius: f.dropletR * u,
        ),
      );
    }
    for (final d in f.chainDroplets) {
      if (d.r > 0) {
        path.addOval(
          Rect.fromCircle(
            center: f.center + Offset(d.x * u, 0),
            radius: d.r * u,
          ),
        );
      }
    }
    if (f.blobRect != null && f.blobK > 0) {
      final b = f.blobRect!;
      path.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: f.center + b.center * u,
            width: b.width * u,
            height: b.height * u,
          ),
          Radius.circular(f.blobRadius * u),
        ),
      );
    }

    // Soft drop shadow
    if (f.shadowAmount * f.strength > 0.005) {
      final shAlpha = (f.shadowAmount * f.strength * 1.4).clamp(0.0, 0.45);
      canvas.drawPath(
        path.shift(Offset(0, f.shadowOffset * u * 0.45)),
        Paint()
          ..color = Colors.black.withValues(alpha: shAlpha)
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            math.max(2.0, f.shadowSoft * u * 0.45),
          ),
      );
    }

    // Fill (tinted or clear frost)
    final fillColor = f.textured
        ? (f.useFrostGradient
            ? f.frostCenter.withValues(alpha: (0.25 + f.frost * 0.72).clamp(0.0, 1.0))
            : f.color.withValues(alpha: f.frost.clamp(0.14, 0.92)))
        : f.color;
    canvas.drawPath(path, Paint()..color = fillColor);

    // Top specular reflection gradient
    if (f.strength > 0.02 && f.topRefl > 0.01) {
      canvas.save();
      canvas.clipPath(path);
      final topRect = Rect.fromLTWH(
        rect.left,
        rect.top,
        rect.width,
        rect.height * 0.55,
      );
      canvas.drawRect(
        topRect,
        Paint()
          ..shader = ui.Gradient.linear(
            topRect.topCenter,
            topRect.bottomCenter,
            [
              Colors.white.withValues(alpha: (0.28 * f.strength).clamp(0.0, 0.4)),
              Colors.white.withValues(alpha: 0.0),
            ],
          ),
      );

      // Pointer light / press glow
      if (f.pointerLightStrength > 0.01) {
        final lc = f.center + f.pointerLightCenter * u;
        final lr = math.max(12.0, f.pointerLightRadius * u);
        canvas.drawCircle(
          lc,
          lr,
          Paint()
            ..shader = ui.Gradient.radial(
              lc,
              lr,
              [
                Colors.white.withValues(alpha: f.pointerLightStrength.clamp(0.0, 0.55)),
                Colors.white.withValues(alpha: 0.0),
              ],
            ),
        );
      }
      if (f.glowAmount > 0.01) {
        final gc = f.center + f.glowCenter * u;
        final gr = math.max(12.0, f.glowRadius * u);
        canvas.drawCircle(
          gc,
          gr,
          Paint()
            ..shader = ui.Gradient.radial(
              gc,
              gr,
              [
                Colors.white.withValues(alpha: (f.glowAmount * 0.14).clamp(0.0, 0.55)),
                Colors.white.withValues(alpha: 0.0),
              ],
            ),
        );
      }
      canvas.restore();
    }

    // Rim highlight + border
    if (f.rim * f.strength > 0.02) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.8, f.rimWidth)
          ..shader = ui.Gradient.linear(
            rect.topLeft,
            rect.bottomRight,
            [
              Colors.white.withValues(alpha: (0.65 * f.strength).clamp(0.0, 0.85)),
              Colors.white.withValues(alpha: (0.14 * f.strength).clamp(0.0, 0.3)),
              Colors.white.withValues(alpha: (0.38 * f.strength).clamp(0.0, 0.5)),
            ],
            const [0.0, 0.5, 1.0],
          ),
      );
    }

    if (f.borderAlpha > 0.005 && f.borderWidth > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = f.borderWidth * u
          ..color = f.border.withValues(alpha: f.borderAlpha),
      );
    }
    if (f.outlineAlpha > 0.005 && f.outlineWidth > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = f.outlineWidth * u
          ..color = f.outline.withValues(alpha: f.outlineAlpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FallbackGlassPainter oldDelegate) => true;
}
