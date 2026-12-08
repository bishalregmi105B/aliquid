import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../engine/glass_optics.dart';
import '../engine/spring.dart';

/// Mode for [GlassDateReel].
enum GlassDateReelMode { datetime, date, time }

/// 20. **Spin** — A cylindrical 3D date and time wheel picker whose reels
/// glide with exponential flick friction, stretch past ends with rubber-band
/// resistance, and settle onto exact entries through a unified center band.
///
/// Geometry & physics match `DATE_REEL` in `glass-date-reel.tsx`:
/// `row = 36`, `angle = 20°`, `radius = 3.36`, `depth = 4`, `fade = cos^1.5`,
/// `friction = e^(-3t)`, `spring = (17.5, 1.04)`.
class GlassDateReel extends StatefulWidget {
  const GlassDateReel({
    this.mode = GlassDateReelMode.datetime,
    this.value,
    this.onChanged,
    this.minYear,
    this.maxYear,
    this.use24Hour = false,
    this.minuteStep = 1,
    super.key,
  });

  final GlassDateReelMode mode;
  final DateTime? value;
  final ValueChanged<DateTime>? onChanged;
  final int? minYear;
  final int? maxYear;
  final bool use24Hour;
  final int minuteStep;

  @override
  State<GlassDateReel> createState() => _GlassDateReelState();
}

class _GlassDateReelState extends State<GlassDateReel> {
  late DateTime _current = widget.value ?? DateTime.now();

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  void didUpdateWidget(covariant GlassDateReel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null && widget.value != oldWidget.value) {
      _current = widget.value!;
    }
  }

  void _update({
    int? year,
    int? month,
    int? day,
    int? hour24,
    int? minute,
  }) {
    final y = year ?? _current.year;
    final m = (month ?? _current.month).clamp(1, 12);
    final maxD = DateTime(y, m + 1, 0).day;
    final d = (day ?? _current.day).clamp(1, maxD);
    final h = (hour24 ?? _current.hour).clamp(0, 23);
    final min = (minute ?? _current.minute).clamp(0, 59);
    final next = DateTime(y, m, d, h, min);
    setState(() => _current = next);
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final minY = widget.minYear ?? (_current.year - 20);
    final maxY = widget.maxYear ?? (_current.year + 20);
    final minCount = (60 / widget.minuteStep).round().clamp(1, 60);

    final showDate = widget.mode != GlassDateReelMode.time;
    final showTime = widget.mode != GlassDateReelMode.date;

    final bandColor = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.black.withValues(alpha: 0.06);

    return SizedBox(
      height: _ReelWheel.rowHeight * 7,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: _ReelWheel.rowHeight + 4,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: bandColor,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showDate) ...[
                _ReelWheel(
                  width: 56,
                  count: 12,
                  cyclic: true,
                  index: _current.month - 1,
                  labelBuilder: (i) => _months[i],
                  tokens: tokens,
                  onSelected: (i) => _update(month: i + 1),
                ),
                _ReelWheel(
                  width: 44,
                  count: DateTime(_current.year, _current.month + 1, 0).day,
                  cyclic: true,
                  index: _current.day - 1,
                  labelBuilder: (i) => '${i + 1}',
                  tokens: tokens,
                  onSelected: (i) => _update(day: i + 1),
                ),
                _ReelWheel(
                  width: 64,
                  count: math.max(1, maxY - minY + 1),
                  cyclic: false,
                  index: (_current.year - minY).clamp(0, maxY - minY),
                  labelBuilder: (i) => '${minY + i}',
                  tokens: tokens,
                  onSelected: (i) => _update(year: minY + i),
                ),
              ],
              if (showDate && showTime) const SizedBox(width: 10),
              if (showTime) ...[
                _ReelWheel(
                  width: 44,
                  count: widget.use24Hour ? 24 : 12,
                  cyclic: true,
                  index: widget.use24Hour
                      ? _current.hour
                      : ((_current.hour % 12 == 0 ? 12 : _current.hour % 12) - 1),
                  labelBuilder: (i) => widget.use24Hour
                      ? i.toString().padLeft(2, '0')
                      : '${i + 1}',
                  tokens: tokens,
                  onSelected: (i) {
                    if (widget.use24Hour) {
                      _update(hour24: i);
                    } else {
                      final isPm = _current.hour >= 12;
                      final h12 = (i + 1) % 12;
                      _update(hour24: h12 + (isPm ? 12 : 0));
                    }
                  },
                ),
                _ReelWheel(
                  width: 44,
                  count: minCount,
                  cyclic: true,
                  index: (_current.minute ~/ widget.minuteStep) % minCount,
                  labelBuilder: (i) =>
                      (i * widget.minuteStep).toString().padLeft(2, '0'),
                  tokens: tokens,
                  onSelected: (i) => _update(minute: i * widget.minuteStep),
                ),
                if (!widget.use24Hour)
                  _ReelWheel(
                    width: 48,
                    count: 2,
                    cyclic: false,
                    index: _current.hour >= 12 ? 1 : 0,
                    labelBuilder: (i) => i == 0 ? 'AM' : 'PM',
                    tokens: tokens,
                    onSelected: (i) {
                      final h12 = _current.hour % 12;
                      _update(hour24: h12 + (i == 1 ? 12 : 0));
                    },
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ReelWheel extends StatefulWidget {
  const _ReelWheel({
    required this.width,
    required this.count,
    required this.cyclic,
    required this.index,
    required this.labelBuilder,
    required this.tokens,
    required this.onSelected,
  });

  final double width;
  final int count;
  final bool cyclic;
  final int index;
  final String Function(int) labelBuilder;
  final GlassTokens tokens;
  final ValueChanged<int> onSelected;

  static const rowHeight = 36.0;
  static const anglePerRow = (20.0 * math.pi) / 180.0;
  static const drumRadius = 3.36;
  static const eyeDepth = 4.0;
  static const fadePower = 1.5;
  static const dragPxPerRow = 42.0;
  static const friction = 3.0;
  static const springConfig = SpringConfig(17.5, 1.04);

  @override
  State<_ReelWheel> createState() => _ReelWheelState();
}

class _ReelWheelState extends State<_ReelWheel>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  final _spring = GlassSpring();
  double _pos = 0.0;
  bool _dragging = false;
  bool _gliding = false;
  double _glideTarget = 0.0;
  double _dragStartY = 0.0;
  double _dragStartPos = 0.0;

  @override
  void initState() {
    super.initState();
    _pos = widget.index.toDouble();
    _spring.reset(_pos);
    _ticker = createTicker(_onTick);
  }

  @override
  void didUpdateWidget(covariant _ReelWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != oldWidget.index && !_dragging && !_gliding) {
      _spring.x = _pos;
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

  int _landIndex(double raw) {
    final i = raw.round();
    if (widget.cyclic) {
      return ((i % widget.count) + widget.count) % widget.count;
    }
    return i.clamp(0, widget.count - 1);
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTick == Duration.zero
        ? 1.0 / 60.0
        : ((elapsed - _lastTick).inMicroseconds / 1e6).clamp(0.001, 0.033);
    _lastTick = elapsed;

    if (_gliding) {
      _pos += (_glideTarget - _pos) * math.min(1.0, dt * _ReelWheel.friction * 2.5);
      if ((_glideTarget - _pos).abs() < 0.04) {
        _gliding = false;
        _spring.x = _pos;
      }
      setState(() {});
      return;
    }

    final target = widget.cyclic
        ? _pos.roundToDouble()
        : _pos.round().clamp(0, widget.count - 1).toDouble();
    final moving = stepSpring(_spring, target, _ReelWheel.springConfig, dt);
    _pos = _spring.x;
    if (!moving) {
      _ticker.stop();
      final landed = _landIndex(_pos);
      if (landed != widget.index) {
        widget.onSelected(landed);
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    const sideRows = 4;
    final centerIdx = _pos.round();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: (d) {
        _dragging = true;
        _gliding = false;
        _dragStartY = d.localPosition.dy;
        _dragStartPos = _pos;
        _ticker.stop();
      },
      onVerticalDragUpdate: (d) {
        final dy = d.localPosition.dy - _dragStartY;
        var next = _dragStartPos - dy / _ReelWheel.dragPxPerRow;
        if (!widget.cyclic) {
          if (next < 0) {
            next = -rubberBand(-next, 3.0, 0.5);
          } else if (next > widget.count - 1) {
            next = (widget.count - 1) +
                rubberBand(next - (widget.count - 1), 3.0, 0.5);
          }
        }
        setState(() => _pos = next);
      },
      onVerticalDragEnd: (d) {
        _dragging = false;
        final vyRows = -d.velocity.pixelsPerSecond.dy / _ReelWheel.dragPxPerRow;
        if (vyRows.abs() > 1.5) {
          final projected = _pos + vyRows / _ReelWheel.friction;
          _glideTarget = widget.cyclic
              ? projected.roundToDouble()
              : projected.round().clamp(0, widget.count - 1).toDouble();
          _gliding = true;
          widget.onSelected(_landIndex(_glideTarget));
        } else {
          final snapped = widget.cyclic
              ? _pos.roundToDouble()
              : _pos.round().clamp(0, widget.count - 1).toDouble();
          _spring.x = _pos;
          widget.onSelected(_landIndex(snapped));
        }
        _wake();
      },
      child: SizedBox(
        width: widget.width,
        height: _ReelWheel.rowHeight * 7,
        child: ClipRect(
          child: Stack(
            alignment: Alignment.center,
            children: [
              for (var k = -sideRows; k <= sideRows; k++)
                _buildRow(centerIdx + k),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(int rawIndex) {
    if (!widget.cyclic && (rawIndex < 0 || rawIndex >= widget.count)) {
      return const SizedBox.shrink();
    }
    final displayIndex =
        ((rawIndex % widget.count) + widget.count) % widget.count;
    final delta = rawIndex - _pos;
    final theta = delta * _ReelWheel.anglePerRow;
    if (theta.abs() >= math.pi * 0.48) return const SizedBox.shrink();

    final sinT = math.sin(theta);
    final cosT = math.cos(theta);
    final scale = _ReelWheel.eyeDepth /
        (_ReelWheel.eyeDepth + _ReelWheel.drumRadius * (1.0 - cosT));
    final yOffset = _ReelWheel.drumRadius *
        _ReelWheel.rowHeight *
        sinT *
        scale;
    final opacity = math.pow(cosT.clamp(0.0, 1.0), _ReelWheel.fadePower).toDouble();
    final isCenter = delta.abs() < 0.5;

    return Transform.translate(
      offset: Offset(0, yOffset),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.diagonal3Values(scale, scale * cosT, 1.0),
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: SizedBox(
            height: _ReelWheel.rowHeight,
            child: Center(
              child: Text(
                widget.labelBuilder(displayIndex),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isCenter ? FontWeight.w600 : FontWeight.w400,
                  color: isCenter
                      ? widget.tokens.text
                      : widget.tokens.textMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
