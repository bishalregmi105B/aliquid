import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../engine/glass_lens_renderer.dart';
import '../engine/glass_optics.dart';
import '../engine/spring.dart';

/// Size presets for [GlassTabs].
enum GlassTabsSize { sm, md, lg }

/// One option in [GlassTabs].
@immutable
class GlassTabOption<T> {
  const GlassTabOption({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final Widget? icon;
}

/// 03. **Travel** — A segmented control whose selection slides as a liquid
/// glass magnifying lens (`GlassLens`).
///
/// While at rest, the selected pill sits flat and opaque. When switching
/// tabs, pressing, or dragging across options, the pill swells into clear
/// refracting glass that magnifies and bends the labels underneath as it travels.
class GlassTabs<T> extends StatefulWidget {
  const GlassTabs({
    required this.options,
    required this.value,
    required this.onValueChange,
    this.size = GlassTabsSize.md,
    this.highlightColor,
    this.trackColor,
    this.borderRadius,
    super.key,
  });

  final List<GlassTabOption<T>> options;
  final T? value;
  final ValueChanged<T> onValueChange;
  final GlassTabsSize size;
  final Color? highlightColor;
  final Color? trackColor;
  final BorderRadius? borderRadius;

  @override
  State<GlassTabs<T>> createState() => _GlassTabsState<T>();
}

class _GlassTabsState<T> extends State<GlassTabs<T>>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  final GlobalKey _rootKey = GlobalKey();
  late List<GlobalKey> _itemKeys;

  final _mx = GlassSpring();
  final _my = GlassSpring();
  final _mw = GlassSpring();
  final _mh = GlassSpring();
  final _press = GlassSpring();

  bool _moving = false;
  bool _pressed = false;
  double? _dragX;
  List<Rect> _itemRects = [];

  @override
  void initState() {
    super.initState();
    _itemKeys = List.generate(widget.options.length, (_) => GlobalKey());
    _ticker = createTicker(_onTick);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureItems(snap: true));
  }

  @override
  void didUpdateWidget(covariant GlassTabs<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.options.length != oldWidget.options.length) {
      _itemKeys = List.generate(widget.options.length, (_) => GlobalKey());
    }
    if (widget.value != oldWidget.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _measureItems(snap: false);
        _wake();
      });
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

  int get _selectedIndex =>
      widget.options.indexWhere((o) => o.value == widget.value);

  void _measureItems({required bool snap}) {
    if (!mounted) return;
    final rootBox = _rootKey.currentContext?.findRenderObject() as RenderBox?;
    if (rootBox == null || !rootBox.hasSize) return;
    final rects = <Rect>[];
    for (final key in _itemKeys) {
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        final offset = box.localToGlobal(Offset.zero, ancestor: rootBox);
        rects.add(offset & box.size);
      }
    }
    if (rects.length != widget.options.length) return;
    _itemRects = rects;
    final idx = _selectedIndex;
    if (idx >= 0 && idx < rects.length) {
      final r = rects[idx];
      if (snap || (!_moving && _mw.x == 0)) {
        _mx.reset(r.center.dx);
        _my.reset(r.center.dy);
        _mw.reset(r.width);
        _mh.reset(r.height);
      }
    }
    setState(() {});
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTick == Duration.zero
        ? 1.0 / 60.0
        : ((elapsed - _lastTick).inMicroseconds / 1e6).clamp(0.001, 0.033);
    _lastTick = elapsed;

    final idx = _selectedIndex;
    if (idx < 0 || idx >= _itemRects.length) {
      _ticker.stop();
      return;
    }

    var goal = _itemRects[idx];
    if (_dragX != null) {
      final minX = _itemRects.first.center.dx;
      final maxX = _itemRects.last.center.dx;
      final cx = _dragX!.clamp(minX, maxX);
      final near = _nearestRect(cx);
      goal = Rect.fromCenter(
        center: Offset(cx, near.center.dy),
        width: near.width,
        height: near.height,
      );
    }

    final spring = _dragX != null ? GlassSprings.drag : GlassSprings.slide;
    final a = stepSpring(_mx, goal.center.dx, spring, dt);
    final b = stepSpring(_my, goal.center.dy, spring, dt);
    final c = stepSpring(_mw, goal.width, spring, dt);
    final d = stepSpring(_mh, goal.height, spring, dt);

    final traveling = _dragX == null &&
        (Offset(_mx.x, _my.x) - goal.center).distance > goal.width * 0.06;
    final open = _pressed || traveling || _dragX != null;
    final e = stepSpring(_press, open ? 1.0 : 0.0, GlassSprings.press, dt);

    final anyMoving = a || b || c || d || e || open;
    _moving = anyMoving || _press.x > 0.02;

    if (!_moving) {
      _ticker.stop();
    }
    setState(() {});
  }

  Rect _nearestRect(double x) {
    var best = _itemRects.first;
    var bestD = double.infinity;
    for (final r in _itemRects) {
      final d = (r.center.dx - x).abs();
      if (d < bestD) {
        bestD = d;
        best = r;
      }
    }
    return best;
  }

  T _nearestValue(double x) {
    var bestIdx = 0;
    var bestD = double.infinity;
    for (var i = 0; i < _itemRects.length; i++) {
      final d = (_itemRects[i].center.dx - x).abs();
      if (d < bestD) {
        bestD = d;
        bestIdx = i;
      }
    }
    return widget.options[bestIdx].value;
  }

  ({double height, double px, double fontSize, double iconSize}) get _metrics =>
      switch (widget.size) {
        GlassTabsSize.sm => (
            height: 28.0,
            px: 12.0,
            fontSize: 12.0,
            iconSize: 14.0,
          ),
        GlassTabsSize.md => (
            height: 32.0,
            px: 14.0,
            fontSize: 13.0,
            iconSize: 16.0,
          ),
        GlassTabsSize.lg => (
            height: 40.0,
            px: 16.0,
            fontSize: 14.0,
            iconSize: 16.0,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final m = _metrics;
    final bgTrack = widget.trackColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.05));
    final highlightCol = widget.highlightColor ??
        (isDark ? const Color(0xFF3F3F46) : Colors.white);
    final radius = widget.borderRadius ?? BorderRadius.circular(999);

    final idx = _selectedIndex;
    final hasLens = _moving && idx >= 0 && _mw.x > 1 && _mh.x > 1;
    final p = _press.x.clamp(-0.12, 1.15);
    final pc = _press.x.clamp(0.0, 1.0);
    final frost = 1.0 - pc;

    const optionUnits = 80.0;
    const opticsScale = (optionUnits * 1.35) / 120.0;
    final unit = math.max(_mh.x / optionUnits, 0.1);
    final to = 1.0 / unit;
    final hx = (_mw.x * 0.5 * (1.0 + 0.12 * p)) * to;
    final hy = (_mh.x * 0.5 * (1.0 + 0.35 * p)) * to;
    final bevel = lerpDoubleVal(optionUnits * 0.42, 62.0 * opticsScale, pc);
    final pillRadius = radius.topLeft.x >= 100
        ? math.min(hx, hy)
        : math.min(radius.topLeft.x * (1.0 + 0.35 * p) * to, math.min(hx, hy));

    final lensFrame = GlassLensFrame(
      center: Offset(_mx.x, _my.x),
      halfSize: Size(hx, hy),
      unit: unit,
      corners: [pillRadius, pillRadius, pillRadius, pillRadius],
      bevel: bevel.clamp(0.5, math.max(0.5, math.min(hx, hy))),
      refract: lerpDoubleVal(6.0, 37.0, pc) * opticsScale * lerpDoubleVal(0.06, 1.0, pc),
      mag: 0.12 * pc,
      disp: 0.12 * pc,
      frost: frost,
      frostBlur: lerpDoubleVal(0.35, 4.0, frost),
      rim: 0.55 * lerpDoubleVal(0.04, 1.0, pc),
      caustic: 0.08 * pc,
      inner: 0.1 * pc,
      topRefl: 0.3 * pc,
      strength: pc,
      color: highlightCol,
      surface: tokens.surface,
      shadowAmount: 0.12 * lerpDoubleVal(0.55, 1.0, pc),
      shadowSoft: 34.0 * opticsScale * lerpDoubleVal(0.6, 1.0, pc),
      shadowOffset: 22.0 * opticsScale * lerpDoubleVal(0.5, 1.0, pc),
      frostCenter: highlightCol,
      frostEdgeColor: highlightCol,
    );

    final rowContent = Padding(
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < widget.options.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            _buildOption(
              i,
              widget.options[i],
              m,
              tokens,
              highlightCol,
              radius,
              hideFlatPill: hasLens,
            ),
          ],
        ],
      ),
    );

    return Listener(
      onPointerDown: (e) {
        _pressed = true;
        _dragX = e.localPosition.dx;
        _wake();
      },
      onPointerMove: (e) {
        if (!_pressed) return;
        _dragX = e.localPosition.dx;
        _wake();
      },
      onPointerUp: (e) {
        _pressed = false;
        if (_dragX != null && _itemRects.isNotEmpty) {
          final picked = _nearestValue(e.localPosition.dx);
          _dragX = null;
          if (picked != widget.value) {
            widget.onValueChange(picked);
          }
        }
        _wake();
      },
      onPointerCancel: (_) {
        _pressed = false;
        _dragX = null;
        _wake();
      },
      child: Container(
        key: _rootKey,
        decoration: BoxDecoration(
          color: bgTrack,
          borderRadius: radius,
        ),
        child: hasLens
            ? GlassLensSurface(
                frame: lensFrame,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: rowContent,
              )
            : rowContent,
      ),
    );
  }

  Widget _buildOption(
    int index,
    GlassTabOption<T> option,
    ({double height, double px, double fontSize, double iconSize}) m,
    GlassTokens tokens,
    Color highlightCol,
    BorderRadius radius, {
    required bool hideFlatPill,
  }) {
    final selected = option.value == widget.value;
    final textColor = selected ? tokens.text : tokens.textMuted;

    return GestureDetector(
      key: _itemKeys[index],
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (option.value != widget.value) {
          widget.onValueChange(option.value);
        }
      },
      child: Container(
        height: m.height,
        padding: EdgeInsets.symmetric(horizontal: m.px),
        decoration: (selected && !hideFlatPill)
            ? BoxDecoration(
                color: highlightCol,
                borderRadius: radius,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              )
            : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (option.icon != null) ...[
              IconTheme.merge(
                data: IconThemeData(size: m.iconSize, color: textColor),
                child: option.icon!,
              ),
              if (option.label.isNotEmpty) const SizedBox(width: 6),
            ],
            if (option.label.isNotEmpty)
              Text(
                option.label,
                style: TextStyle(
                  fontSize: m.fontSize,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
