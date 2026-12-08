import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'spring.dart';

/// Live geometry record of a button-like glass surface registered for cohesion.
class GlassCohesionEntry {
  GlassCohesionEntry({
    required this.key,
    required this.rectInScreen,
    required this.cornerRadius,
    required this.restHeight,
    required this.unit,
  });

  final Object key;
  Rect rectInScreen;
  double cornerRadius;
  double restHeight;
  double unit;
}

/// Coordinates button cohesion (`COHESION` in `engine.ts`) across sibling
/// glass controls inside a subtree so nearby buttons smoothly melt together
/// with a shared liquid bridge.
class GlassCohesionController extends ChangeNotifier {
  final Map<Object, GlassCohesionEntry> _entries = {};

  void register(GlassCohesionEntry entry) {
    final prev = _entries[entry.key];
    if (prev != null &&
        prev.rectInScreen == entry.rectInScreen &&
        prev.cornerRadius == entry.cornerRadius) {
      return;
    }
    _entries[entry.key] = entry;
    notifyListeners();
  }

  void unregister(Object key) {
    if (_entries.remove(key) != null) {
      notifyListeners();
    }
  }

  /// Finds the nearest neighbor within `cohesionSoftness`, returning its
  /// offset and bridge softness `k` in design units of [selfKey].
  ({Offset center, Size halfSize, double radius, double bridgeK})? nearestFor(
    Object selfKey,
  ) {
    if (!GlassCohesionConstants.enabled) return null;
    final a = _entries[selfKey];
    if (a == null || a.unit <= 0) return null;

    GlassCohesionEntry? best;
    double bestGap = double.infinity;
    double bestK = 0.0;

    for (final b in _entries.values) {
      if (identical(b.key, selfKey)) continue;
      final soft = GlassCohesionConstants.softness(
        math.min(a.restHeight, b.restHeight),
      );
      if (soft <= 0) continue;

      final gapX = (b.rectInScreen.center.dx - a.rectInScreen.center.dx).abs() -
          a.rectInScreen.width / 2 -
          b.rectInScreen.width / 2;
      final gapY = (b.rectInScreen.center.dy - a.rectInScreen.center.dy).abs() -
          a.rectInScreen.height / 2 -
          b.rectInScreen.height / 2;
      final gap = math.max(gapX, gapY);

      final k = soft * (1.0 - smoothStep(0.5, 1.0, gap / soft));
      if (k > 0.05 && gap < bestGap) {
        bestGap = gap;
        bestK = k;
        best = b;
      }
    }

    if (best == null) return null;
    final to = 1.0 / a.unit;
    final delta = best.rectInScreen.center - a.rectInScreen.center;
    return (
      center: Offset(delta.dx * to, delta.dy * to),
      halfSize: Size(
        best.rectInScreen.width * 0.5 * to,
        best.rectInScreen.height * 0.5 * to,
      ),
      radius: best.cornerRadius * to,
      bridgeK: bestK * to,
    );
  }
}

/// Provides a [GlassCohesionController] to descendant `GlassButton`s so
/// adjacent buttons melt into one body when they approach or swell.
class GlassCohesionScope extends StatefulWidget {
  const GlassCohesionScope({required this.child, super.key});

  final Widget child;

  static GlassCohesionController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_GlassCohesionInherited>()
        ?.controller;
  }

  @override
  State<GlassCohesionScope> createState() => _GlassCohesionScopeState();
}

class _GlassCohesionScopeState extends State<GlassCohesionScope> {
  final _controller = GlassCohesionController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _GlassCohesionInherited(
      controller: _controller,
      child: widget.child,
    );
  }
}

class _GlassCohesionInherited extends InheritedWidget {
  const _GlassCohesionInherited({
    required this.controller,
    required super.child,
  });

  final GlassCohesionController controller;

  @override
  bool updateShouldNotify(_GlassCohesionInherited oldWidget) =>
      controller != oldWidget.controller;
}
