import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../engine/glass_cohesion.dart';
import '../engine/glass_lens_renderer.dart';
import '../engine/glass_optics.dart';
import '../engine/spring.dart';

/// Core Liquid Glass wrapper widget that turns any [child] into an interactive
/// refracting glass surface with spring physics, pointer glow, rubber-band drag
/// pull, gooey droplet separation, chain budding, and neighbor cohesion.
class GlassLayer extends StatefulWidget {
  const GlassLayer({
    required this.child,
    this.material = GlassMaterial.clear,
    this.droplet = GlassDropletMode.none,
    this.chainDroplets = const [],
    this.tint = 0.6,
    this.blur = 0.0,
    this.color,
    this.borderRadius,
    this.swell = true,
    this.pull = true,
    this.isButton = true,
    this.cohesion = true,
    this.enabled = true,
    this.pulseToken,
    this.pulseHold = 0.16,
    this.restHeight,
    this.optics,
    this.blobRect,
    this.blobRadius = 0.0,
    this.blobK = 0.0,
    this.blobNeckX = 0.0,
    this.blobNeckW = 0.0,
    this.blobOwnMaterial = false,
    this.blobFrostCover = 0.0,
    this.blobFrostBlur = 0.0,
    this.blobColor,
    this.padding = const EdgeInsets.all(24),
    this.onTap,
    super.key,
  });

  final Widget child;
  final GlassMaterial material;
  final GlassDropletMode droplet;
  final List<({double x, double r})> chainDroplets;
  final double tint;
  final double blur;
  final Color? color;
  final BorderRadius? borderRadius;
  final bool swell;
  final bool pull;
  final bool isButton;
  final bool cohesion;
  final bool enabled;
  final Object? pulseToken;
  final double pulseHold;
  final double? restHeight;
  final GlassOptics? optics;

  final Rect? blobRect;
  final double blobRadius;
  final double blobK;
  final double blobNeckX;
  final double blobNeckW;
  final bool blobOwnMaterial;
  final double blobFrostCover;
  final double blobFrostBlur;
  final Color? blobColor;

  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  State<GlassLayer> createState() => _GlassLayerState();
}

class _GlassLayerState extends State<GlassLayer>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  final GlobalKey _hostKey = GlobalKey();

  // Springs matching glass-layer.tsx + engine.ts
  final _press = GlassSpring();
  final _hoverX = GlassSpring();
  final _hoverY = GlassSpring();
  final _dropOut = GlassSpring();
  final _pullX = GlassSpring();
  final _pullY = GlassSpring();
  final _glow = GlassSpring();
  final _glowSpread = GlassSpring();
  final _pointerLight = GlassSpring();

  bool _pressed = false;
  bool _hovered = false;
  double _glowHold = 0.0;
  double _glowLevel = 0.0;
  double _pulseRemaining = 0.0;
  Offset _pressLocal = Offset.zero;
  Offset _dragStartGlobal = Offset.zero;
  Offset _dragNowGlobal = Offset.zero;
  double _cursorMix = 0.0;
  Offset _lightDir = const Offset(0.6, -0.8);
  Size _measuredSize = const Size(120, 44);
  GlassCohesionController? _cohesion;

  @override
  void initState() {
    super.initState();
    _dropOut.x = widget.droplet == GlassDropletMode.apart ? 1.0 : 0.0;
    _ticker = createTicker(_onTick);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureHost());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cohesion =
        (widget.isButton && widget.cohesion)
            ? GlassCohesionScope.maybeOf(context)
            : null;
  }

  @override
  void didUpdateWidget(covariant GlassLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.droplet != oldWidget.droplet) {
      if (oldWidget.droplet != GlassDropletMode.none &&
          widget.droplet != GlassDropletMode.none) {
        // Nod swell when droplet splits or merges
        _hoverX.v += 8.0;
        _hoverY.v += 6.0;
      }
      _wake();
    }
    if (widget.pulseToken != oldWidget.pulseToken &&
        widget.pulseToken != null) {
      _triggerPulse();
    }
    if (widget.blobK != oldWidget.blobK ||
        widget.blobRect != oldWidget.blobRect ||
        widget.chainDroplets.length != oldWidget.chainDroplets.length) {
      _wake();
    }
    _scheduleMeasure();
  }

  @override
  void dispose() {
    _cohesion?.unregister(this);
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

  void _triggerPulse() {
    _pulseRemaining = widget.pulseHold;
    _hoverX.v += 24.0;
    _hoverY.v += 20.0;
    _flashGlow(Offset.zero);
    _wake();
  }

  void _flashGlow(Offset localFromCenter) {
    _pressLocal = localFromCenter;
    if (_glow.x < 0.08) {
      _glowSpread.reset(0.0);
    }
    final isSmall = _measuredSize.width <= _measuredSize.height * 2.2;
    _glowHold = GlassGlowConstants.hold;
    _glowLevel = math.min(
      math.max(_glow.x, 0.0) + 1.0,
      GlassGlowConstants.stack,
    );
    if (isSmall) {
      _glow.v = math.max(_glow.v, 2.0);
    }
  }

  void _scheduleMeasure() {
    if (_measurePending || !mounted) return;
    _measurePending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measurePending = false;
      _measureHost();
    });
  }

  bool _measurePending = false;

  void _measureHost() {
    if (!mounted) return;
    final box = _hostKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    if (box.size != _measuredSize) {
      setState(() => _measuredSize = box.size);
    }
    if (widget.isButton && widget.cohesion && _cohesion != null) {
      final origin = box.localToGlobal(Offset.zero);
      final h = widget.restHeight ?? box.size.height;
      final r = _resolveBorderRadius(box.size);
      _cohesion!.register(
        GlassCohesionEntry(
          key: this,
          rectInScreen: origin & box.size,
          cornerRadius: r.topLeft.x,
          restHeight: h,
          unit: h / 120.0,
        ),
      );
    }
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTick == Duration.zero
        ? 1.0 / 60.0
        : ((elapsed - _lastTick).inMicroseconds / 1e6).clamp(0.001, 0.033);
    _lastTick = elapsed;

    final reduced =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    if (reduced) {
      _press.reset(_pressed ? 1.0 : 0.0);
      _hoverX.reset(_hovered ? 1.0 : 0.0);
      _hoverY.reset(_hovered ? 1.0 : 0.0);
      _dropOut.reset(widget.droplet == GlassDropletMode.apart ? 1.0 : 0.0);
      _pullX.reset(0.0);
      _pullY.reset(0.0);
      _glow.reset(0.0);
      _glowSpread.reset(0.0);
      _pointerLight.reset(_pressed ? 1.0 : 0.0);
      _ticker.stop();
      setState(() {});
      return;
    }

    var moving = false;

    if (_pulseRemaining > 0) {
      _pulseRemaining = math.max(0.0, _pulseRemaining - dt);
      moving = true;
    }

    final pressTarget = (_pressed || _pulseRemaining > 0) && widget.swell
        ? 1.0
        : 0.0;
    final hoverTarget = (_hovered || _pulseRemaining > 0) && widget.swell
        ? 1.0
        : 0.0;

    if (stepSpring(_press, pressTarget, GlassSprings.press, dt)) moving = true;
    if (stepSpring(_hoverX, hoverTarget, GlassSprings.hoverX, dt)) moving = true;
    if (stepSpring(_hoverY, hoverTarget, GlassSprings.hoverY, dt)) moving = true;

    final dropTarget = widget.droplet == GlassDropletMode.apart
        ? (_pressed ? 0.0 : 1.0)
        : 0.0;
    final dropSpring = dropTarget > _dropOut.x
        ? GlassSprings.dropletOut
        : GlassSprings.dropletIn;
    if (stepSpring(_dropOut, dropTarget, dropSpring, dt)) moving = true;

    // Rubber-band pull while pressed
    double targetPullX = 0.0;
    double targetPullY = 0.0;
    if (_pressed && widget.pull && widget.swell && GlassPullConstants.enabled) {
      final w = math.max(_measuredSize.width, 1.0);
      final h = math.max(_measuredSize.height, 1.0);
      final maxSide = math.max(w, h);
      final small = maxSide <= GlassPullConstants.smallUntil;
      final limit = small
          ? GlassPullConstants.smallReach +
              GlassPullConstants.smallReachPerPx * maxSide
          : math.min(
              GlassPullConstants.reachMax,
              GlassPullConstants.reach +
                  GlassPullConstants.reachPerPx * maxSide,
            );
      final delta = _dragNowGlobal - _dragStartGlobal;
      targetPullX = rubberBand(delta.dx, limit, GlassPullConstants.resistance);
      targetPullY = rubberBand(delta.dy, limit, GlassPullConstants.resistance);
    }
    final pullSpring = _pressed
        ? SpringConfig(
            (2.0 * math.pi) /
                (GlassPullConstants.follow +
                    GlassPullConstants.followPerPx *
                        math.max(_measuredSize.width, _measuredSize.height)),
            1.0,
          )
        : const SpringConfig(
            (2.0 * math.pi) / GlassPullConstants.release,
            1.0 - GlassPullConstants.releaseBounce,
          );
    if (stepSpring(_pullX, targetPullX, pullSpring, dt)) moving = true;
    if (stepSpring(_pullY, targetPullY, pullSpring, dt)) moving = true;

    // GLOW flash spring
    if (_glowHold > 0 || _glow.x > 0.004 || _pressed) {
      final isSmall = _measuredSize.width <= _measuredSize.height * 2.2;
      final riseSpeed = isSmall
          ? GlassGlowConstants.smallRiseSpeed
          : GlassGlowConstants.riseSpeed;
      final lit = _pressed || _glowHold > 0;
      if (_glowHold > 0) _glowHold = math.max(0.0, _glowHold - dt);
      final gMoving = stepSpring(
        _glow,
        lit ? _glowLevel : 0.0,
        SpringConfig(lit ? riseSpeed : GlassGlowConstants.fadeSpeed, 1.0),
        dt,
      );
      final sMoving = stepSpring(
        _glowSpread,
        (lit || _glow.x > 0.004) ? 1.0 : 0.0,
        const SpringConfig(GlassGlowConstants.spreadSpeed, 1.0),
        dt,
      );
      if (gMoving || sMoving || _glowHold > 0) moving = true;
    }

    // Pointer LIGHT spring
    final lightTarget = _pressed && GlassLightConstants.enabled ? 1.0 : 0.0;
    final lightConfig = _pressed
        ? SpringConfig(
            (2.0 * math.pi) / GlassLightConstants.rise,
            (1.0 - GlassLightConstants.riseBounce).clamp(0.05, 1.0),
          )
        : const SpringConfig((2.0 * math.pi) / GlassLightConstants.fade, 1.0);
    if (stepSpring(_pointerLight, lightTarget, lightConfig, dt)) moving = true;

    // Cursor light mix
    final mixTarget = _hovered ? 1.0 : 0.0;
    if ((_cursorMix - mixTarget).abs() > 0.005) {
      _cursorMix += (mixTarget - _cursorMix) * math.min(1.0, dt * 6.0);
      moving = true;
    } else {
      _cursorMix = mixTarget;
    }

    if (!moving) _ticker.stop();
    setState(() {});
  }

  BorderRadius _resolveBorderRadius(Size size) {
    if (widget.borderRadius != null) return widget.borderRadius!;
    return BorderRadius.circular(math.min(size.width, size.height) * 0.5);
  }

  GlassLensFrame _buildFrame(BuildContext context, Size size) {
    final tokens = GlassTokens.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final opts = GlassPresets.button.merge(widget.optics);
    final darkOpts = opts.dark;

    final h = math.max(widget.restHeight ?? size.height, 1.0);
    final unit = h / 120.0;
    final to = 1.0 / unit;

    final pressVal = _press.x.clamp(-0.12, 1.15);
    final growX = 1.0 +
        (widget.swell
            ? (_hoverX.x * 0.04 + pressVal * 0.08).clamp(-0.05, 0.25)
            : 0.0);
    final growY = 1.0 +
        (widget.swell
            ? (_hoverY.x * 0.04 + pressVal * 0.08).clamp(-0.05, 0.25)
            : 0.0);

    // Pull stretch
    final maxSide = math.max(size.width, size.height);
    final small = maxSide <= GlassPullConstants.smallUntil;
    final stretchMax = small
        ? GlassPullConstants.smallStretchMax
        : GlassPullConstants.stretchMax;
    final kx = math.min(
      stretchMax,
      (GlassPullConstants.stretch * _pullX.x.abs()) / math.max(size.width, 1.0) +
          GlassPullConstants.stretchPerSpeed * _pullX.v.abs(),
    );
    final ky = math.min(
      stretchMax,
      (GlassPullConstants.stretch * _pullY.x.abs()) / math.max(size.height, 1.0) +
          GlassPullConstants.stretchPerSpeed * _pullY.v.abs(),
    );
    final sx = (1.0 + kx) / math.sqrt(1.0 + ky);
    final sy = (1.0 + ky) / math.sqrt(1.0 + kx);

    final hx = (size.width * 0.5 * to) * growX;
    final hy = (size.height * 0.5 * to) * growY;
    final br = _resolveBorderRadius(size);
    final corners = [
      br.topLeft.x * to,
      br.topRight.x * to,
      br.bottomRight.x * to,
      br.bottomLeft.x * to,
    ];

    // Droplet (ActionButton / Input)
    double bodyX = 0.0;
    double dropletX = 0.0;
    double dropletR = 0.0;
    double dropletK = 0.0;
    if (widget.droplet != GlassDropletMode.none) {
      final dOut = _dropOut.x.clamp(0.0, 1.2);
      final dropRadius = (size.height * 0.5) * to;
      final gap = size.height * 0.25 * to;
      final pullBack = (dropRadius * 2.0 + gap) * 0.5 * dOut;
      bodyX = -pullBack;
      dropletX = (size.width * 0.5 * to) - dropRadius;
      dropletR = dropRadius * (0.65 + 0.35 * dOut.clamp(0.0, 1.0));
      dropletK = (1.0 - dOut.clamp(0.0, 1.0)) * 42.0 + 4.0;
    }

    final clear = widget.material == GlassMaterial.clear;
    final baseTintColor = opts.tintColor ??
        (isDark
            ? (darkOpts?.tintColor ?? const Color(0xFF000000))
            : const Color(0xFFFFFFFF));
    final effectiveTint = isDark && darkOpts?.tint != null
        ? darkOpts!.tint!
        : widget.tint;
    final fillCol = widget.color ?? baseTintColor;

    final lightMul = opts.light ?? 1.0;
    final bendMode = opts.bendMode ?? GlassBendMode.edge;
    final isRadial = bendMode == GlassBendMode.radial;
    final isBezel = bendMode == GlassBendMode.bezel;

    final bevel = ((size.height * 0.42 * to) * (opts.bevel ?? 1.0))
        .clamp(0.5, math.max(0.5, math.min(hx, hy)));

    final isSmall = size.width <= size.height * 2.2;
    final reach = isSmall
        ? GlassGlowConstants.smallReach +
            GlassGlowConstants.smallSpread * _glowSpread.x.clamp(0.0, 1.0)
        : GlassGlowConstants.reach +
            GlassGlowConstants.spread * _glowSpread.x.clamp(0.0, 1.0);

    final ptrSpan = (GlassLightConstants.size * 2.0 * math.max(hx, hy)).clamp(
      GlassLightConstants.sizeMin * to,
      GlassLightConstants.sizeMax * to,
    );
    final ptrStr = isDark
        ? GlassLightConstants.strengthDark
        : GlassLightConstants.strength;

    final borderCol = isDark && darkOpts?.borderColor != null
        ? darkOpts!.borderColor!
        : (opts.borderColor ?? const Color(0xFFFFFFFF));
    final borderA = isDark && darkOpts?.borderAlpha != null
        ? darkOpts!.borderAlpha!
        : (opts.borderAlpha ?? 0.0);
    final outlineCol = isDark && darkOpts?.outlineColor != null
        ? darkOpts!.outlineColor!
        : (opts.outlineColor ?? const Color(0xFF000000));
    final outlineA = isDark && darkOpts?.outlineAlpha != null
        ? darkOpts!.outlineAlpha!
        : (opts.outlineAlpha ?? 0.0);

    final near = (widget.isButton && widget.cohesion)
        ? _cohesion?.nearestFor(this)
        : null;

    return GlassLensFrame(
      center: Offset(size.width * 0.5, size.height * 0.5),
      halfSize: Size(hx, hy),
      unit: unit,
      corners: corners,
      bevel: bevel.toDouble(),
      stretchX: sx,
      stretchY: sy,
      bodyX: bodyX,
      dropletX: dropletX,
      dropletR: dropletR,
      dropletK: dropletK,
      chainDroplets: widget.chainDroplets
          .map((d) => (x: d.x * to, r: d.r * to))
          .toList(),
      blobRect: widget.blobRect == null
          ? null
          : Rect.fromLTRB(
              widget.blobRect!.left * to,
              widget.blobRect!.top * to,
              widget.blobRect!.right * to,
              widget.blobRect!.bottom * to,
            ),
      blobRadius: widget.blobRadius * to,
      blobK: widget.blobK * to,
      blobNeckX: widget.blobNeckX * to,
      blobNeckW: widget.blobNeckW * to,
      blobOwnMaterial: widget.blobOwnMaterial,
      blobFrostCover: widget.blobFrostCover,
      blobFrostBlur: widget.blobFrostBlur * to,
      blobColor: widget.blobColor ?? fillCol,
      refract: (isRadial || isBezel) ? 0.0 : 37.0 * (opts.refraction ?? 1.0),
      mag: opts.magnify ?? 0.0,
      disp: opts.dispersion ?? 0.12,
      frost: clear ? effectiveTint : 0.0,
      frostBlur: widget.blur * to,
      frostMix: opts.frostMix ?? 1.0,
      frostEdge: opts.frostEdge ?? 1.0,
      saturation: opts.saturation ?? 1.0,
      bendCurve: opts.bendCurve ?? 1.6,
      edgeBand: 0.35 * (opts.bendDepth ?? 1.0),
      radial: isRadial ? (size.height * 0.065 * to) * (opts.refraction ?? 1.0) : 0.0,
      bezelDepth: isBezel
          ? ((opts.bendDepth ?? 0.3) * math.min(hx, hy))
          : 0.0,
      bezelBend: isBezel
          ? ((opts.refraction ?? 2.0) * 0.5 * (opts.bendDepth ?? 0.3) * math.min(hx, hy))
          : 0.0,
      bezelZoom: opts.zoom ?? 1.0,
      bezelSplit: (opts.dispersion ?? 0.6) * 0.2,
      bezelShine: opts.rimShine ?? 0.0,
      rim: 0.55 * (opts.rim ?? 1.0) * lightMul,
      rimWidth: opts.rimWidth ?? 1.0,
      fresnel: 1.0 * (opts.fresnel ?? 1.0) * lightMul,
      inner: 0.1 * (opts.inner ?? 1.0) * lightMul,
      topRefl: 0.3 * (opts.reflection ?? 1.0) * lightMul,
      topBase: 0.02 * lightMul,
      caustic: 0.08 * (opts.caustic ?? 1.0) * lightMul,
      strength: 1.0,
      lightDir: _lightDir,
      lightMix: (opts.cursorLight ?? true) ? _cursorMix : 0.0,
      textured: clear,
      color: fillCol,
      surface: tokens.surface,
      shadowAmount: 0.12 * (opts.shadow ?? 1.0),
      shadowSoft: 34.0 * (opts.shadowSoftness ?? 1.0),
      shadowOffset: 22.0 * (opts.shadowOffset ?? 1.0),
      shadowFlush: opts.shadowFlush ?? false,
      border: borderCol,
      borderAlpha: borderA,
      borderWidth: (opts.borderWidth ?? 1.0) * to,
      outline: outlineCol,
      outlineAlpha: outlineA,
      outlineWidth: (opts.outlineWidth ?? 1.0) * to,
      glowCenter: _pressLocal * to,
      glowRadius: size.height * reach * to,
      glowAmount: _glow.x.clamp(0.0, 3.0) * GlassGlowConstants.amount,
      pointerLightCenter: _pressLocal * to,
      pointerLightRadius: ptrSpan,
      pointerLightStrength:
          (widget.isButton || lightMul > 0) ? _pointerLight.x.clamp(0.0, 1.0) * ptrStr : 0.0,
      frostCenter: tokens.frostCenter,
      frostEdgeColor: tokens.frostEdge,
      nearCenter: near?.center ?? Offset.zero,
      nearHalfSize: near?.halfSize ?? Size.zero,
      nearRadius: near?.radius ?? 0.0,
      nearK: near?.bridgeK ?? 0.0,
      hasNear: near != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final frame = _buildFrame(context, _measuredSize);

    Widget content = GlassLensSurface(
      frame: frame,
      padding: widget.padding,
      enabled: widget.enabled,
      child: widget.child,
    );

    if (_pullX.x != 0 || _pullY.x != 0) {
      content = Transform.translate(
        offset: Offset(_pullX.x, _pullY.x),
        child: content,
      );
    }

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onEnter: (e) {
        _hovered = true;
        _updateLightDir(e.localPosition);
        _wake();
      },
      onHover: (e) {
        _updateLightDir(e.localPosition);
        if (_hovered) setState(() {});
      },
      onExit: (_) {
        _hovered = false;
        _wake();
      },
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (e) {
          _pressed = true;
          _dragStartGlobal = e.position;
          _dragNowGlobal = e.position;
          final center = Offset(
            _measuredSize.width * 0.5,
            _measuredSize.height * 0.5,
          );
          _flashGlow(e.localPosition - center);
          _updateLightDir(e.localPosition);
          _wake();
        },
        onPointerMove: (e) {
          _dragNowGlobal = e.position;
          _updateLightDir(e.localPosition);
          if (_pressed) _wake();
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
          behavior: HitTestBehavior.translucent,
          onTap: widget.onTap,
          child: NotificationListener<SizeChangedLayoutNotification>(
            onNotification: (_) {
              _scheduleMeasure();
              return false;
            },
            child: SizeChangedLayoutNotifier(
              child: KeyedSubtree(
                key: _hostKey,
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _updateLightDir(Offset local) {
    final center = Offset(
      _measuredSize.width * 0.5,
      _measuredSize.height * 0.5,
    );
    final d = local - center;
    if (d.distance > 0.5) {
      _lightDir = d / d.distance;
    }
  }
}

/// Letter-by-letter blur swap for text, or soft blur-rise swap for widgets,
/// matching `GlassSwap` in `glass-layer.tsx`.
class GlassSwap extends StatefulWidget {
  const GlassSwap({
    this.child,
    this.text,
    this.style,
    this.tempo,
    super.key,
  });

  final Widget? child;
  final String? text;
  final TextStyle? style;
  final GlassTempo? tempo;

  @override
  State<GlassSwap> createState() => _GlassSwapState();
}

class _GlassSwapState extends State<GlassSwap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  String? _shownText;
  int _turn = 0;

  Duration get _duration {
    final t = widget.tempo ?? GlassTempoController.current;
    return t == GlassTempo.quick
        ? const Duration(milliseconds: 250)
        : const Duration(milliseconds: 380);
  }

  @override
  void initState() {
    super.initState();
    _shownText = widget.text;
    _controller = AnimationController(vsync: this, duration: _duration, value: 1.0);
  }

  @override
  void didUpdateWidget(covariant GlassSwap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text ||
        widget.child?.key != oldWidget.child?.key) {
      _shownText = widget.text;
      _turn++;
      _controller.duration = _duration;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_turn == 0) {
      return widget.text != null
          ? Text(widget.text!, style: widget.style)
          : (widget.child ?? const SizedBox.shrink());
    }

    if (_shownText != null) {
      final chars = _shownText!.characters.toList();
      return AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < chars.length; i++)
                _buildAnimatedChar(chars[i], i, chars.length),
            ],
          );
        },
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_controller.value);
        final sigma = (1.0 - t) * 4.0;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1.0 - t) * 4.0),
            child: sigma > 0.2
                ? ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(
                      sigmaX: sigma,
                      sigmaY: sigma,
                    ),
                    child: child,
                  )
                : child,
          ),
        );
      },
      child: widget.child ?? const SizedBox.shrink(),
    );
  }

  Widget _buildAnimatedChar(String ch, int index, int total) {
    final delay = (index * 0.04).clamp(0.0, 0.45);
    final localT =
        ((_controller.value - delay) / math.max(1.0 - delay, 0.2)).clamp(0.0, 1.0);
    final curved = Curves.easeOut.transform(localT);
    final sigma = (1.0 - curved) * 6.0;

    Widget letter = Text(ch, style: widget.style);
    if (sigma > 0.2) {
      letter = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: letter,
      );
    }
    return Opacity(
      opacity: curved,
      child: letter,
    );
  }
}

/// Reveals a word beside an icon (or cross-fades between them) over 320ms
/// using Apple's symmetric cubic-bezier(0.4, 0, 0.6, 1) (`GLASS_REVEAL`).
class GlassReveal extends StatelessWidget {
  const GlassReveal({
    required this.icon,
    required this.word,
    required this.shown,
    this.keepIcon = true,
    this.gap = 8.0,
    super.key,
  });

  final Widget icon;
  final Widget word;
  final bool shown;
  final bool keepIcon;
  final double gap;

  static const curve = Cubic(0.4, 0.0, 0.6, 1.0);
  static const duration = Duration(milliseconds: 320);

  @override
  Widget build(BuildContext context) {
    if (keepIcon) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          AnimatedSize(
            duration: duration,
            curve: curve,
            alignment: Alignment.centerLeft,
            child: shown
                ? AnimatedOpacity(
                    duration: duration,
                    curve: curve,
                    opacity: 1.0,
                    child: Padding(
                      padding: EdgeInsets.only(left: gap),
                      child: word,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      );
    }

    return AnimatedCrossFade(
      duration: duration,
      firstCurve: curve,
      secondCurve: curve,
      sizeCurve: curve,
      crossFadeState:
          shown ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      firstChild: icon,
      secondChild: word,
    );
  }
}
