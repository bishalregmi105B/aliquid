import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import 'glass_layer.dart';

/// Size presets for [GlassInput].
enum GlassInputSize { sm, md, lg }

/// 16. **Type** — A liquid glass text field whose clear button pinches off
/// as a separated droplet while text is present and melts back in when empty.
///
/// When [errorText] or [invalid] transitions to active, plays the exact
/// `INPUT_SHAKE` (`[0, -2, 2, -2, 2, 0]` over 200ms) and displays a spring-animated
/// [GlassInputError] pill below the field.
class GlassInput extends StatefulWidget {
  const GlassInput({
    this.controller,
    this.placeholder,
    this.label,
    this.errorText,
    this.invalid = false,
    this.shake = true,
    this.clearable = true,
    this.size = GlassInputSize.md,
    this.material = GlassMaterial.clear,
    this.tint = 0.74,
    this.blur = 3.5,
    this.start,
    this.end,
    this.obscureText = false,
    this.keyboardType,
    this.disabled = false,
    this.readOnly = false,
    this.onChanged,
    this.onSubmitted,
    this.width = 288.0,
    this.optics,
    super.key,
  });

  final TextEditingController? controller;
  final String? placeholder;
  final String? label;
  final String? errorText;
  final bool invalid;
  final bool shake;
  final bool clearable;
  final GlassInputSize size;
  final GlassMaterial material;
  final double tint;
  final double blur;
  final Widget? start;
  final Widget? end;
  final bool obscureText;
  final TextInputType? keyboardType;
  final bool disabled;
  final bool readOnly;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final double width;
  final GlassOptics? optics;

  @override
  State<GlassInput> createState() => _GlassInputState();
}

class _GlassInputState extends State<GlassInput>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  late final AnimationController _shakeController;
  bool _hasText = false;
  bool _wasInvalid = false;

  static const _shakeSteps = [0.0, -2.0, 2.0, -2.0, 2.0, 0.0];

  ({double height, double pad, double fontSize}) get _m => switch (widget.size) {
        GlassInputSize.sm => (height: 32.0, pad: 12.0, fontSize: 13.0),
        GlassInputSize.md => (height: 40.0, pad: 16.0, fontSize: 14.0),
        GlassInputSize.lg => (height: 48.0, pad: 18.0, fontSize: 16.0),
      };

  @override
  void initState() {
    super.initState();
    _hasText = _controller.text.isNotEmpty;
    _wasInvalid = widget.invalid || widget.errorText != null;
    _controller.addListener(_onTextChanged);
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void didUpdateWidget(covariant GlassInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nowInvalid = widget.invalid || widget.errorText != null;
    if (nowInvalid && !_wasInvalid && widget.shake) {
      _shakeController.forward(from: 0.0);
    }
    _wasInvalid = nowInvalid;
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    if (widget.controller == null) _controller.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final next = _controller.text.isNotEmpty;
    if (next != _hasText) {
      setState(() => _hasText = next);
    }
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final m = _m;
    final out =
        widget.clearable && _hasText && !widget.disabled && !widget.readOnly;
    final mergedOptics = GlassPresets.field.merge(widget.optics);
    final dropletGap = m.height * 1.25 - m.pad * 0.5;

    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final t = _shakeController.value;
        final seg = (t * (_shakeSteps.length - 1)).clamp(0.0, 4.999);
        final i = seg.floor();
        final frac = Curves.easeIn.transform(seg - i);
        final dx = _shakeSteps[i] + (_shakeSteps[i + 1] - _shakeSteps[i]) * frac;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: SizedBox(
        width: widget.width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.label != null) ...[
              Text(
                widget.label!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: tokens.text,
                ),
              ),
              const SizedBox(height: 6),
            ],
            Opacity(
              opacity: widget.disabled ? 0.45 : 1.0,
              child: GlassLayer(
                material: widget.material,
                droplet: widget.clearable
                    ? (out ? GlassDropletMode.apart : GlassDropletMode.merged)
                    : GlassDropletMode.none,
                tint: widget.tint,
                blur: widget.blur,
                swell: false,
                pull: false,
                isButton: false,
                optics: mergedOptics,
                child: SizedBox(
                  height: m.height,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          left: m.pad,
                          right: out ? m.pad + dropletGap : m.pad,
                        ),
                        child: Row(
                          children: [
                            if (widget.start != null) ...[
                              Opacity(
                                opacity: 0.6,
                                child: DefaultTextStyle.merge(
                                  style: TextStyle(
                                    fontSize: m.fontSize,
                                    color: tokens.text,
                                  ),
                                  child: IconTheme.merge(
                                    data: IconThemeData(
                                      size: 16,
                                      color: tokens.text,
                                    ),
                                    child: widget.start!,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                enabled: !widget.disabled,
                                readOnly: widget.readOnly,
                                obscureText: widget.obscureText,
                                keyboardType: widget.keyboardType,
                                onChanged: widget.onChanged,
                                onSubmitted: widget.onSubmitted,
                                style: TextStyle(
                                  fontSize: m.fontSize,
                                  fontWeight: FontWeight.w500,
                                  color: tokens.text,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                  hintText: widget.placeholder,
                                  hintStyle: TextStyle(
                                    fontWeight: FontWeight.w400,
                                    color: tokens.text.withValues(alpha: 0.5),
                                  ),
                                ),
                              ),
                            ),
                            if (widget.end != null) ...[
                              const SizedBox(width: 8),
                              Opacity(
                                opacity: 0.6,
                                child: DefaultTextStyle.merge(
                                  style: TextStyle(
                                    fontSize: m.fontSize,
                                    color: tokens.text,
                                  ),
                                  child: widget.end!,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (widget.clearable)
                        Positioned(
                          right: 0,
                          width: m.height,
                          height: m.height,
                          child: IgnorePointer(
                            ignoring: !out,
                            child: GestureDetector(
                              onTap: out ? _clear : null,
                              child: AnimatedOpacity(
                                duration: Duration(milliseconds: out ? 300 : 150),
                                opacity: out ? 0.7 : 0.0,
                                child: AnimatedScale(
                                  duration:
                                      Duration(milliseconds: out ? 300 : 150),
                                  scale: out ? 1.0 : 0.4,
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                    color: tokens.text,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (widget.errorText != null) ...[
              const SizedBox(height: 6),
              GlassInputError(message: widget.errorText!),
            ],
          ],
        ),
      ),
    );
  }
}

/// Animated validation error pill matching Lué Studio's `INPUT_ERROR` timing
/// (rises in on a spring, optionally hides after `hideAfter`).
class GlassInputError extends StatefulWidget {
  const GlassInputError({
    required this.message,
    this.hideAfter = const Duration(seconds: 2),
    super.key,
  });

  final String message;
  final Duration? hideAfter;

  @override
  State<GlassInputError> createState() => _GlassInputErrorState();
}

class _GlassInputErrorState extends State<GlassInputError>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _hideTimer;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    )..forward();
    _armHide();
  }

  void _armHide() {
    _hideTimer?.cancel();
    if (widget.hideAfter != null) {
      _hideTimer = Timer(widget.hideAfter!, () {
        if (!mounted) return;
        setState(() => _leaving = true);
        _controller.reverse();
      });
    }
  }

  @override
  void didUpdateWidget(covariant GlassInputError oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.message != oldWidget.message) {
      _leaving = false;
      _controller.forward(from: 0.0);
      _armHide();
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        if (t <= 0.01 && _leaving) return const SizedBox.shrink();
        final dy = _leaving ? -20.0 * (1.0 - t) : 20.0 * (1.0 - t);
        final scale = _leaving ? 1.0 + 0.4 * (1.0 - t) : 0.9 + 0.1 * t;
        final blur = (1.0 - t) * (_leaving ? 12.0 : 4.0);
        Widget pill = Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
        if (blur > 0.3) {
          pill = ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: pill,
          );
        }
        return pill;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: tokens.systemRed.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: tokens.systemRed.withValues(alpha: 0.3),
            width: 0.8,
          ),
        ),
        child: Text(
          widget.message,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: tokens.systemRed,
          ),
        ),
      ),
    );
  }
}
