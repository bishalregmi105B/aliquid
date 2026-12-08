import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../engine/glass_optics.dart';
import '../engine/spring.dart';
import 'glass_layer.dart';

/// How a [GlassPopup] opens from its anchor button.
enum GlassPopupOpening {
  /// Surface swells out of the anchor, attaches by a gooey neck that thins
  /// and snaps, and closes by playing the motion backwards (`GlassSelect`, `GlassDropdownMenu`).
  stretch,

  /// Anchor unfolds and morphs directly into the card surface over itself
  /// (`GlassPopover`, `GlassDropdownMenu(over: ...)`).
  morph,

  /// Anchor's glass grows directly into the menu along the side where the menu
  /// lies (`GlassMenu`).
  grow,
}

/// Direction a morphing popup enters from.
enum GlassPopupFrom { top, bottom }

/// Coordinates an animated Liquid Glass popup overlay attached to an anchor widget.
class GlassPopupController extends ChangeNotifier {
  GlassPopupController({
    this.opening = GlassPopupOpening.stretch,
    this.from = GlassPopupFrom.top,
    this.matchWidth = false,
    this.tempo,
  });

  final GlassPopupOpening opening;
  final GlassPopupFrom from;
  final bool matchWidth;
  final GlassTempo? tempo;

  bool _isOpen = false;
  bool get isOpen => _isOpen;

  final GlobalKey anchorKey = GlobalKey();
  OverlayEntry? _entry;

  void open(
    BuildContext context, {
    required Widget Function(BuildContext, Animation<double> progress, VoidCallback close)
        builder,
    Alignment targetAnchor = Alignment.bottomCenter,
    Alignment followerAnchor = Alignment.topCenter,
    Offset offset = const Offset(0, 10),
  }) {
    if (_isOpen) return;
    final box = anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final anchorRect = box.localToGlobal(Offset.zero) & box.size;

    _isOpen = true;
    notifyListeners();

    _entry = OverlayEntry(
      builder: (ctx) => _GlassPopupOverlayHost(
        anchorRect: anchorRect,
        opening: opening,
        from: from,
        matchWidth: matchWidth,
        tempo: tempo,
        offset: offset,
        onDismissed: _removeEntry,
        contentBuilder: builder,
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(_entry!);
  }

  void close() {
    if (!_isOpen) return;
    _isOpen = false;
    notifyListeners();
  }

  void _removeEntry() {
    _entry?.remove();
    _entry = null;
    if (_isOpen) {
      _isOpen = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _entry?.remove();
    _entry = null;
    super.dispose();
  }
}

class _GlassPopupOverlayHost extends StatefulWidget {
  const _GlassPopupOverlayHost({
    required this.anchorRect,
    required this.opening,
    required this.from,
    required this.matchWidth,
    required this.tempo,
    required this.offset,
    required this.onDismissed,
    required this.contentBuilder,
  });

  final Rect anchorRect;
  final GlassPopupOpening opening;
  final GlassPopupFrom from;
  final bool matchWidth;
  final GlassTempo? tempo;
  final Offset offset;
  final VoidCallback onDismissed;
  final Widget Function(
    BuildContext,
    Animation<double> progress,
    VoidCallback close,
  ) contentBuilder;

  @override
  State<_GlassPopupOverlayHost> createState() => _GlassPopupOverlayHostState();
}

class _GlassPopupOverlayHostState extends State<_GlassPopupOverlayHost>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  final _progress = GlassSpring(0.0, 0.0);
  final _neck = GlassSpring(1.0, 0.0);
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _beginClose() {
    if (_closing) return;
    setState(() => _closing = true);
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

    final tempo = widget.tempo ?? GlassTempoController.current;
    final quick = tempo == GlassTempo.quick;
    final target = _closing ? 0.0 : 1.0;

    final SpringConfig spring;
    switch (widget.opening) {
      case GlassPopupOpening.stretch:
        final speed = _closing
            ? GlassGooeyConstants.closeSpeed *
                (quick ? GlassQuickConstants.stretchClose : 1.0)
            : GlassGooeyConstants.openSpeed *
                (quick ? GlassQuickConstants.stretchOpen : 1.0);
        spring = SpringConfig(speed, GlassGooeyConstants.openDamping);
      case GlassPopupOpening.morph:
        final speed = _closing
            ? GlassMorphConstants.closeSpeed *
                (quick ? GlassQuickConstants.morphClose : 1.0)
            : GlassMorphConstants.crossSpeed *
                (quick ? GlassQuickConstants.morphOpen : 1.0);
        spring = SpringConfig(
          speed,
          _closing ? 1.0 : GlassMorphConstants.crossDamping,
        );
      case GlassPopupOpening.grow:
        final period = _closing
            ? (quick ? GlassQuickConstants.menuClose : GlassMenuConstants.close)
            : (quick ? GlassQuickConstants.menuOpen : GlassMenuConstants.open);
        final bounce = _closing
            ? GlassMenuConstants.closeBounce
            : GlassMenuConstants.openBounce;
        spring = SpringConfig(
          (2.0 * math.pi) / period,
          (1.0 - bounce).clamp(0.1, 1.0),
        );
    }

    final moving = stepSpring(_progress, target, spring, dt);
    final detached = _progress.x > GlassGooeyConstants.detachAt;
    stepSpring(
      _neck,
      detached ? 0.0 : 1.0,
      const SpringConfig(GlassGooeyConstants.snapSpeed, 1.0),
      dt,
    );

    if (_closing && _progress.x <= 0.015) {
      _ticker.stop();
      widget.onDismissed();
      return;
    }

    if (!moving && !_closing) {
      _ticker.stop();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final p = _progress.x.clamp(0.0, 1.15);
    final pc = _progress.x.clamp(0.0, 1.0);
    final anchor = widget.anchorRect;

    final minWidth = widget.matchWidth ? anchor.width : 176.0;
    final placeBelow = anchor.bottom + 240 < screen.height;

    final double top;
    if (widget.opening == GlassPopupOpening.morph) {
      top = (anchor.center.dy - 90).clamp(16.0, screen.height - 260);
    } else if (placeBelow) {
      top = anchor.bottom + widget.offset.dy;
    } else {
      top = math.max(16.0, anchor.top - widget.offset.dy - 220);
    }
    final left = (anchor.center.dx - minWidth * 0.5)
        .clamp(12.0, math.max(12.0, screen.width - minWidth - 12.0))
        .toDouble();

    final scaleY = switch (widget.opening) {
      GlassPopupOpening.stretch => lerpDoubleVal(0.35, 1.0, p),
      GlassPopupOpening.morph => lerpDoubleVal(0.45, 1.0, p),
      GlassPopupOpening.grow => lerpDoubleVal(0.28, 1.0, p),
    };
    final scaleX = switch (widget.opening) {
      GlassPopupOpening.stretch => lerpDoubleVal(0.88, 1.0, p),
      GlassPopupOpening.morph => lerpDoubleVal(0.65, 1.0, p),
      GlassPopupOpening.grow => lerpDoubleVal(0.75, 1.0, p),
    };

    final blurSigma = (1.0 - pc) * 5.0;
    final anim = AlwaysStoppedAnimation<double>(pc);

    // Optional gooey neck tether during initial stretch detach
    final neckFactor =
        widget.opening == GlassPopupOpening.stretch ? _neck.x.clamp(0.0, 1.0) : 0.0;
    final pullOffset = widget.opening == GlassPopupOpening.stretch
        ? (placeBelow ? -1.0 : 1.0) *
            GlassGooeyConstants.neckPull *
            neckFactor *
            (1.0 - pc)
        : 0.0;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _beginClose,
          ),
        ),
        Positioned(
          left: left,
          top: top + pullOffset,
          child: Transform.scale(
            scaleX: scaleX,
            scaleY: scaleY,
            alignment: widget.opening == GlassPopupOpening.morph
                ? Alignment.center
                : (placeBelow ? Alignment.topCenter : Alignment.bottomCenter),
            child: Opacity(
              opacity: (pc * 1.4).clamp(0.0, 1.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: minWidth,
                  maxWidth: math.min(screen.width - 24, 340),
                  maxHeight: 320,
                ),
                child: _buildSurface(
                  context,
                  blurSigma: blurSigma,
                  child: widget.contentBuilder(context, anim, _beginClose),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSurface(
    BuildContext context, {
    required double blurSigma,
    required Widget child,
  }) {
    final tokens = GlassTokens.of(context);
    const radius = BorderRadius.all(Radius.circular(24));

    Widget inner = DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Color(0x1B000000),
            blurRadius: 48,
            offset: Offset(0, 20),
          ),
          BoxShadow(
            color: Color(0x0B000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: GlassLayer(
        material: GlassMaterial.clear,
        tint: 0.6,
        blur: 10.25,
        borderRadius: radius,
        swell: false,
        pull: false,
        isButton: false,
        optics: GlassPresets.pane,
        padding: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: DefaultTextStyle.merge(
            style: TextStyle(fontSize: 15, color: tokens.text),
            child: child,
          ),
        ),
      ),
    );

    if (blurSigma > 0.3) {
      inner = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: inner,
      );
    }
    return Material(color: Colors.transparent, child: inner);
  }
}

/// Anchored trigger wrapper that attaches a [GlassPopupController] to a glass
/// button host.
class GlassPopupAnchor extends StatelessWidget {
  const GlassPopupAnchor({
    required this.controller,
    required this.child,
    super.key,
  });

  final GlassPopupController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: controller.anchorKey,
      child: child,
    );
  }
}
