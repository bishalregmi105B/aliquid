import 'dart:async';

import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import '../engine/spring.dart';
import 'glass_button.dart';
import 'glass_layer.dart';

/// Lifecycle state of a [GlassActionButton].
enum GlassActionState { idle, pending, success }

/// 02. **Merge** — An async action button whose trailing icon starts as a
/// separated liquid droplet that melts into the body when pressed.
///
/// - **Idle**: `[ Label ] ( → )` — trailing droplet separated by a liquid gap.
/// - **Pending**: `[ PendingLabel ◌ ]` — droplet merges in; spinner rotates.
/// - **Success**: `[ SuccessLabel ✓ ]` — animated checkmark stroke + celebratory
///   pulse swell.
class GlassActionButton extends StatefulWidget {
  const GlassActionButton({
    required this.label,
    required this.onAction,
    this.pendingLabel,
    this.successLabel,
    this.errorLabel,
    this.onActionError,
    this.resetAfter,
    this.resetKey,
    this.icon,
    this.material = GlassMaterial.clear,
    this.size = GlassButtonSize.md,
    this.tint = 0.6,
    this.color,
    this.foregroundColor,
    this.disabled = false,
    this.tempo,
    this.optics,
    super.key,
  });

  final String label;
  final FutureOr<void> Function() onAction;
  final String? pendingLabel;
  final String? successLabel;
  final String? errorLabel;
  final void Function(Object error)? onActionError;
  final Duration? resetAfter;
  final Object? resetKey;
  final Widget? icon;
  final GlassMaterial material;
  final GlassButtonSize size;
  final double tint;
  final Color? color;
  final Color? foregroundColor;
  final bool disabled;
  final GlassTempo? tempo;
  final GlassOptics? optics;

  @override
  State<GlassActionButton> createState() => _GlassActionButtonState();
}

class _GlassActionButtonState extends State<GlassActionButton>
    with SingleTickerProviderStateMixin {
  GlassActionState _state = GlassActionState.idle;
  bool _failed = false;
  int _pulseCount = 0;
  int _runId = 0;
  Timer? _resetTimer;
  late final AnimationController _checkController;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void didUpdateWidget(covariant GlassActionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.resetKey != oldWidget.resetKey) {
      _runId++;
      _resetTimer?.cancel();
      _checkController.reset();
      setState(() {
        _state = GlassActionState.idle;
        _failed = false;
      });
    }
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    _checkController.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    if (_state != GlassActionState.idle || widget.disabled) return;
    final id = ++_runId;
    setState(() {
      _failed = false;
      _state = GlassActionState.pending;
    });

    try {
      await widget.onAction();
      if (!mounted || id != _runId) return;
      _checkController.forward(from: 0.0);
      setState(() {
        _state = GlassActionState.success;
        _pulseCount++;
      });
      if (widget.resetAfter != null) {
        _resetTimer?.cancel();
        _resetTimer = Timer(widget.resetAfter!, () {
          if (!mounted || id != _runId) return;
          _checkController.reset();
          setState(() => _state = GlassActionState.idle);
        });
      }
    } catch (e) {
      if (mounted && id == _runId) {
        setState(() {
          _state = GlassActionState.idle;
          _failed = true;
        });
      }
      widget.onActionError?.call(e);
    }
  }

  ({double height, double padLeft, double apart, double merged, double icon})
      get _metrics => switch (widget.size) {
            GlassButtonSize.sm => (
                height: 32.0,
                padLeft: 16.0,
                apart: 52.0,
                merged: 30.0,
                icon: 14.0,
              ),
            GlassButtonSize.md => (
                height: 40.0,
                padLeft: 20.0,
                apart: 65.0,
                merged: 36.0,
                icon: 16.0,
              ),
            GlassButtonSize.lg => (
                height: 48.0,
                padLeft: 24.0,
                apart: 78.0,
                merged: 42.0,
                icon: 18.0,
              ),
            GlassButtonSize.xl => (
                height: 56.0,
                padLeft: 28.0,
                apart: 90.0,
                merged: 48.0,
                icon: 20.0,
              ),
          };

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final m = _metrics;
    final fg = widget.foregroundColor ??
        (widget.material == GlassMaterial.tinted ? Colors.white : tokens.text);
    final apart = _state == GlassActionState.idle;

    final currentLabel = switch (_state) {
      GlassActionState.pending => widget.pendingLabel ?? widget.label,
      GlassActionState.success => widget.successLabel ?? widget.label,
      GlassActionState.idle =>
        _failed ? (widget.errorLabel ?? widget.label) : widget.label,
    };

    return Opacity(
      opacity: widget.disabled ? 0.45 : 1.0,
      child: GlassLayer(
        material: widget.material,
        droplet: apart ? GlassDropletMode.apart : GlassDropletMode.merged,
        tint: widget.tint,
        color: widget.color ??
            (widget.material == GlassMaterial.tinted ? tokens.accent : null),
        pulseToken: _pulseCount,
        pulseHold: 0.65,
        swell: !widget.disabled,
        pull: !widget.disabled,
        optics: widget.optics,
        onTap: widget.disabled ? null : _run,
        child: SizedBox(
          height: m.height,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: m.padLeft),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: const Cubic(0.2, 0.8, 0.2, 1.0),
                child: GlassSwap(
                  text: currentLabel,
                  tempo: widget.tempo ?? GlassTempo.quick,
                  style: TextStyle(
                    fontSize: m.height <= 32 ? 13 : (m.height >= 48 ? 15 : 14),
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 320),
                curve: const Cubic(0.2, 0.8, 0.2, 1.0),
                width: apart ? m.apart : m.merged,
                height: m.height,
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: m.height,
                  height: m.height,
                  child: Center(
                    child: _buildGlyph(fg, m.icon),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlyph(Color fg, double iconSize) {
    if (_state == GlassActionState.pending) {
      return SizedBox(
        width: iconSize,
        height: iconSize,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(fg),
        ),
      );
    }
    if (_state == GlassActionState.success) {
      return AnimatedBuilder(
        animation: _checkController,
        builder: (context, _) {
          return CustomPaint(
            size: Size.square(iconSize),
            painter: _AnimatedCheckPainter(
              progress: Curves.easeInOutCubic.transform(_checkController.value),
              color: fg,
            ),
          );
        },
      );
    }
    return IconTheme.merge(
      data: IconThemeData(size: iconSize, color: fg),
      child: widget.icon ?? const Icon(Icons.arrow_forward_rounded),
    );
  }
}

class _AnimatedCheckPainter extends CustomPainter {
  const _AnimatedCheckPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.01) return;
    final path = Path()
      ..moveTo(size.width * 0.18, size.height * 0.53)
      ..lineTo(size.width * 0.43, size.height * 0.78)
      ..lineTo(size.width * 0.82, size.height * 0.25);
    final metrics = path.computeMetrics().first;
    final extracted = metrics.extractPath(0.0, metrics.length * progress);
    canvas.drawPath(
      extracted,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _AnimatedCheckPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
