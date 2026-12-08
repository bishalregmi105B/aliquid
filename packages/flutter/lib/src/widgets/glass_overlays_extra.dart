import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import 'glass_button.dart';
import 'glass_display.dart';
import 'glass_layer.dart';

/// Style variant for [GlassProgressIndicator].
enum GlassProgressStyle { linear, circular, ring }

/// Liquid Glass progress indicator & meter gauge (`linear`, `circular`, `ring`).
class GlassProgressIndicator extends StatelessWidget {
  const GlassProgressIndicator({
    this.value,
    this.style = GlassProgressStyle.linear,
    this.color,
    this.size = 44.0,
    this.label,
    super.key,
  });

  /// Progress in `0..1`, or `null` for indeterminate.
  final double? value;
  final GlassProgressStyle style;
  final Color? color;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final accent = color ?? tokens.accent;

    if (style == GlassProgressStyle.linear) {
      return GlassLayer(
        material: GlassMaterial.clear,
        tint: 0.55,
        blur: 4.0,
        swell: false,
        pull: false,
        isButton: false,
        optics: GlassPresets.pane,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 10,
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: tokens.track.withValues(alpha: 0.4),
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
        ),
      );
    }

    return GlassLayer(
      material: GlassMaterial.clear,
      tint: 0.6,
      blur: 6.0,
      borderRadius: BorderRadius.circular(size),
      swell: false,
      pull: false,
      isButton: false,
      optics: GlassPresets.pane,
      padding: const EdgeInsets.all(8),
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: value,
              strokeWidth: style == GlassProgressStyle.ring ? 5.0 : 3.2,
              backgroundColor: tokens.track.withValues(alpha: 0.3),
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
            if (label != null)
              Text(
                label!,
                style: TextStyle(
                  fontSize: size * 0.24,
                  fontWeight: FontWeight.w700,
                  color: tokens.text,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// iOS-style 12-tick spinning activity indicator inside a frosted capsule.
class GlassActivityIndicator extends StatelessWidget {
  const GlassActivityIndicator({this.radius = 12.0, super.key});

  final double radius;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: BorderRadius.circular(999),
      padding: const EdgeInsets.all(10),
      child: CupertinoActivityIndicator(radius: radius),
    );
  }
}

/// Shimmering frosted Liquid Glass skeleton loading placeholder.
class GlassSkeletonLoader extends StatefulWidget {
  const GlassSkeletonLoader({
    this.width = double.infinity,
    this.height = 18.0,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    super.key,
  });

  final double width;
  final double height;
  final BorderRadius borderRadius;

  @override
  State<GlassSkeletonLoader> createState() => _GlassSkeletonLoaderState();
}

class _GlassSkeletonLoaderState extends State<GlassSkeletonLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final s = -0.5 + _ctrl.value * 2.0;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            gradient: LinearGradient(
              colors: [
                tokens.text.withValues(alpha: 0.06),
                tokens.text.withValues(alpha: 0.14),
                tokens.text.withValues(alpha: 0.06),
              ],
              stops: [
                (s - 0.3).clamp(0.0, 1.0),
                s.clamp(0.0, 1.0),
                (s + 0.3).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Shows a floating Liquid Glass bottom snackbar (`ScaffoldMessenger` style).
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showGlassSnackBar(
  BuildContext context, {
  required String message,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 3),
}) {
  final tokens = GlassTokens.of(context);
  return ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      duration: duration,
      content: GlassLayer(
        material: GlassMaterial.clear,
        tint: 0.72,
        blur: 10.25,
        borderRadius: BorderRadius.circular(22),
        swell: false,
        pull: false,
        isButton: false,
        optics: GlassPresets.pane,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: tokens.text,
                  ),
                ),
              ),
              if (actionLabel != null && onAction != null)
                TextButton(
                  onPressed: onAction,
                  child: Text(
                    actionLabel,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: tokens.accent,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Persistent top or inline frosted Liquid Glass notification banner.
class GlassBanner extends StatelessWidget {
  const GlassBanner({
    required this.content,
    this.leading,
    this.actions = const [],
    super.key,
  });

  final Widget content;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassContainer(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (leading != null) ...[
                IconTheme.merge(
                  data: IconThemeData(color: tokens.accent, size: 22),
                  child: leading!,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: DefaultTextStyle.merge(
                  style: TextStyle(fontSize: 14, color: tokens.text),
                  child: content,
                ),
              ),
            ],
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}

/// Frosted Liquid Glass tooltip wrapper.
class GlassTooltip extends StatelessWidget {
  const GlassTooltip({
    required this.message,
    required this.child,
    super.key,
  });

  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return Tooltip(
      message: message,
      decoration: BoxDecoration(
        color: tokens.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: tokens.text.withValues(alpha: 0.12),
          width: 0.6,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      textStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: tokens.text,
      ),
      child: child,
    );
  }
}

/// Opens a draggable iOS 26 Liquid Glass modal bottom sheet with a glass
/// drag handle and rounded upper corners.
Future<T?> showGlassBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  double tint = 0.72,
  double blur = 12.0,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: isScrollControlled,
    elevation: 0,
    builder: (ctx) {
      final tokens = GlassTokens.of(ctx);
      final bottomPad = MediaQuery.paddingOf(ctx).bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(10, 0, 10, math.max(10.0, bottomPad)),
        child: GlassLayer(
          material: GlassMaterial.clear,
          tint: tint,
          blur: blur,
          borderRadius: BorderRadius.circular(34),
          swell: false,
          pull: false,
          isButton: false,
          optics: GlassPresets.pane,
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 38,
                height: 4.5,
                decoration: BoxDecoration(
                  color: tokens.text.withValues(alpha: 0.24),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                child: builder(ctx),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Action entry for [showGlassActionSheet].
@immutable
class GlassActionSheetItem {
  const GlassActionSheetItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.destructive = false,
  });

  final String label;
  final VoidCallback onPressed;
  final Widget? icon;
  final bool destructive;
}

/// Opens an iOS 26 Liquid Glass action sheet with grouped action rows and a
/// separated Cancel capsule at the bottom.
Future<void> showGlassActionSheet({
  required BuildContext context,
  String? title,
  String? message,
  required List<GlassActionSheetItem> actions,
  String cancelLabel = 'Cancel',
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (ctx) {
      final tokens = GlassTokens.of(ctx);
      final bottomPad = MediaQuery.paddingOf(ctx).bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, math.max(12.0, bottomPad)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassLayer(
              material: GlassMaterial.clear,
              tint: 0.72,
              blur: 12.0,
              borderRadius: BorderRadius.circular(28),
              swell: false,
              pull: false,
              isButton: false,
              optics: GlassPresets.pane,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (title != null || message != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                      child: Column(
                        children: [
                          if (title != null)
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: tokens.textMuted,
                              ),
                            ),
                          if (message != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              message,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: tokens.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0 || title != null || message != null)
                      const GlassDivider(),
                    InkWell(
                      onTap: () {
                        Navigator.of(ctx).pop();
                        actions[i].onPressed();
                      },
                      child: SizedBox(
                        height: 54,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (actions[i].icon != null) ...[
                              IconTheme.merge(
                                data: IconThemeData(
                                  size: 20,
                                  color: actions[i].destructive
                                      ? tokens.systemRed
                                      : tokens.systemBlue,
                                ),
                                child: actions[i].icon!,
                              ),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              actions[i].label,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w500,
                                color: actions[i].destructive
                                    ? tokens.systemRed
                                    : tokens.systemBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            GlassButton(
              size: GlassButtonSize.lg,
              label: cancelLabel,
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      );
    },
  );
}

/// Command entry for [showGlassCommandPalette].
@immutable
class GlassCommand {
  const GlassCommand({
    required this.label,
    required this.onSelect,
    this.subtitle,
    this.icon,
    this.shortcut,
  });

  final String label;
  final VoidCallback onSelect;
  final String? subtitle;
  final Widget? icon;
  final String? shortcut;
}

/// Opens a Spotlight-style Liquid Glass command palette modal.
Future<void> showGlassCommandPalette({
  required BuildContext context,
  required List<GlassCommand> commands,
  String placeholder = 'Type a command or search…',
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Command Palette',
    barrierColor: Colors.black.withValues(alpha: 0.25),
    pageBuilder: (ctx, _, __) {
      return _CommandPaletteModal(
        commands: commands,
        placeholder: placeholder,
      );
    },
  );
}

class _CommandPaletteModal extends StatefulWidget {
  const _CommandPaletteModal({
    required this.commands,
    required this.placeholder,
  });

  final List<GlassCommand> commands;
  final String placeholder;

  @override
  State<_CommandPaletteModal> createState() => _CommandPaletteModalState();
}

class _CommandPaletteModalState extends State<_CommandPaletteModal> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final q = _query.toLowerCase();
    final matches = widget.commands
        .where((c) => c.label.toLowerCase().contains(q))
        .toList();

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
          child: Material(
            color: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: GlassContainer(
                borderRadius: BorderRadius.circular(28),
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: tokens.textMuted,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              autofocus: true,
                              onChanged: (v) => setState(() => _query = v),
                              style: TextStyle(fontSize: 16, color: tokens.text),
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                hintText: widget.placeholder,
                                hintStyle: TextStyle(color: tokens.textMuted),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const GlassDivider(),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 280),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: matches.length,
                        itemBuilder: (ctx, i) {
                          final cmd = matches[i];
                          return ListTile(
                            dense: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            leading: cmd.icon,
                            title: Text(
                              cmd.label,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: tokens.text,
                              ),
                            ),
                            subtitle: cmd.subtitle != null
                                ? Text(cmd.subtitle!)
                                : null,
                            trailing: cmd.shortcut != null
                                ? Text(
                                    cmd.shortcut!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: tokens.textMuted,
                                    ),
                                  )
                                : null,
                            onTap: () {
                              Navigator.of(context).pop();
                              cmd.onSelect();
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Long-press / right-click iOS-style Liquid Glass context menu around [child].
class GlassContextMenu extends StatelessWidget {
  const GlassContextMenu({
    required this.child,
    required this.actions,
    super.key,
  });

  final Widget child;
  final List<GlassActionSheetItem> actions;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => showGlassActionSheet(
        context: context,
        actions: actions,
      ),
      onSecondaryTap: () => showGlassActionSheet(
        context: context,
        actions: actions,
      ),
      child: child,
    );
  }
}
