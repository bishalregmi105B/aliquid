import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import '../engine/spring.dart';
import 'glass_layer.dart';

/// Action button visual variant inside [GlassDialog].
enum GlassDialogActionVariant { quiet, solid, destructive }

/// One action button in [GlassDialog].
@immutable
class GlassDialogAction {
  const GlassDialogAction({
    required this.label,
    required this.onPressed,
    this.variant = GlassDialogActionVariant.quiet,
  });

  final String label;
  final VoidCallback onPressed;
  final GlassDialogActionVariant variant;
}

/// Shows a 17. **Rise** Liquid Glass dialog or alert dialog using iOS 26
/// Alert proportions (`38px` concentric corners, `48px` capsule actions,
/// spring rise from `0.92` scale).
Future<T?> showGlassDialog<T>({
  required BuildContext context,
  required String title,
  String? description,
  Widget? icon,
  Widget? content,
  List<GlassDialogAction> actions = const [],
  bool alert = false,
  bool barrierDismissible = true,
  double dim = 0.3,
  double tint = 0.6,
  double blur = 10.25,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: !alert && barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: dim.clamp(0.0, 1.0)),
    transitionDuration: const Duration(milliseconds: 500),
    pageBuilder: (ctx, animation, secondaryAnimation) {
      return Center(
        child: GlassDialog(
          title: title,
          description: description,
          icon: icon,
          content: content,
          actions: actions,
          alert: alert,
          tint: tint,
          blur: blur,
        ),
      );
    },
    transitionBuilder: (ctx, animation, secondaryAnimation, child) {
      final entering = animation.status == AnimationStatus.forward ||
          animation.status == AnimationStatus.completed;
      final t = animation.value;
      final scale = entering
          ? _springSample(t)
          : lerpDoubleVal(0.97, 1.0, Curves.easeOut.transform(t));
      return Opacity(
        opacity: (t * 2.0).clamp(0.0, 1.0),
        child: Transform.scale(scale: scale, child: child),
      );
    },
  );
}

double _springSample(double t) {
  // Matches Dialog's omega 16, zeta 0.6 spring from 0.92 -> 1.0
  final s = GlassSpring(0.92, 0.0);
  const steps = 12;
  final dt = (t * 0.5) / steps;
  for (var i = 0; i < steps; i++) {
    stepSpring(s, 1.0, GlassSprings.press, dt);
  }
  return t >= 0.99 ? 1.0 : s.x;
}

/// 17. **Rise** — Liquid Glass alert/dialog pane with concentric capsule
/// actions and iOS 26 HIG spacing.
class GlassDialog extends StatelessWidget {
  const GlassDialog({
    required this.title,
    this.description,
    this.icon,
    this.content,
    this.actions = const [],
    this.alert = false,
    this.tint = 0.6,
    this.blur = 10.25,
    this.stackActions,
    super.key,
  });

  final String title;
  final String? description;
  final Widget? icon;
  final Widget? content;
  final List<GlassDialogAction> actions;
  final bool alert;
  final double tint;
  final double blur;
  final bool? stackActions;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final screenW = MediaQuery.sizeOf(context).width;
    final maxW = math.min(alert ? 320.0 : 448.0, screenW - 32.0);
    final stacked = stackActions ?? actions.length > 2;
    const radius = BorderRadius.all(Radius.circular(38));

    return Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW, minWidth: 260),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: Color(0x29000000),
                blurRadius: 70,
                offset: Offset(0, 28),
              ),
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 36,
                offset: Offset(0, 16.5),
              ),
            ],
          ),
          child: GlassLayer(
            material: GlassMaterial.clear,
            tint: tint,
            blur: blur,
            borderRadius: radius,
            swell: false,
            pull: false,
            isButton: false,
            optics: GlassPresets.pane,
            padding: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 23, 22, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (icon != null) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: tokens.text.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: IconTheme.merge(
                          data: IconThemeData(size: 24, color: tokens.text),
                          child: icon!,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      height: 22 / 17,
                      fontWeight: FontWeight.w600,
                      color: tokens.text,
                    ),
                  ),
                  if (description != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      description!,
                      style: TextStyle(
                        fontSize: 15,
                        height: 20 / 15,
                        color: tokens.text.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                  if (content != null) ...[
                    const SizedBox(height: 14),
                    content!,
                  ],
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    if (stacked)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = actions.length - 1; i >= 0; i--) ...[
                            if (i < actions.length - 1)
                              const SizedBox(height: 10),
                            _DialogActionButton(
                              action: actions[i],
                              tokens: tokens,
                            ),
                          ],
                        ],
                      )
                    else
                      Row(
                        children: [
                          for (var i = 0; i < actions.length; i++) ...[
                            if (i > 0) const SizedBox(width: 10),
                            Expanded(
                              child: _DialogActionButton(
                                action: actions[i],
                                tokens: tokens,
                              ),
                            ),
                          ],
                        ],
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogActionButton extends StatelessWidget {
  const _DialogActionButton({required this.action, required this.tokens});

  final GlassDialogAction action;
  final GlassTokens tokens;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    switch (action.variant) {
      case GlassDialogActionVariant.quiet:
        bg = tokens.text.withValues(alpha: 0.1);
        fg = tokens.text;
      case GlassDialogActionVariant.solid:
        bg = tokens.systemBlue;
        fg = Colors.white;
      case GlassDialogActionVariant.destructive:
        bg = tokens.text.withValues(alpha: 0.1);
        fg = tokens.systemRed;
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: action.onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.center,
          child: Text(
            action.label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}
