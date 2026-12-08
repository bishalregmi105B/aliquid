import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import 'glass_button.dart';
import 'glass_layer.dart';

/// Semantic type of a [GlassToastData] notification.
enum GlassToastType { info, success, warning, error, loading }

/// Data payload for a toast rendered by [GlassToaster].
@immutable
class GlassToastData {
  const GlassToastData({
    required this.id,
    required this.title,
    this.description,
    this.type = GlassToastType.info,
    this.actionLabel,
    this.onAction,
    this.duration = const Duration(seconds: 4),
    this.icon,
  });

  final String id;
  final String title;
  final String? description;
  final GlassToastType type;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration? duration;
  final Widget? icon;
}

/// Controller for pushing and dismissing [GlassToastData] notifications.
class GlassToastController extends ChangeNotifier {
  final List<GlassToastData> _items = [];
  final Map<String, Timer> _timers = {};
  bool _expanded = false;
  int _seq = 0;

  List<GlassToastData> get items => List.unmodifiable(_items);
  bool get expanded => _expanded;

  void setExpanded(bool value) {
    if (_expanded == value) return;
    _expanded = value;
    notifyListeners();
  }

  String show({
    required String title,
    String? description,
    GlassToastType type = GlassToastType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration = const Duration(seconds: 4),
    Widget? icon,
  }) {
    final id = 'glass-toast-${++_seq}';
    final toast = GlassToastData(
      id: id,
      title: title,
      description: description,
      type: type,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
      icon: icon,
    );
    _items.insert(0, toast);
    _armTimer(toast);
    notifyListeners();
    return id;
  }

  String success(String title, {String? description}) => show(
        title: title,
        description: description,
        type: GlassToastType.success,
      );

  String error(String title, {String? description}) => show(
        title: title,
        description: description,
        type: GlassToastType.error,
      );

  void dismiss(String id) {
    _timers.remove(id)?.cancel();
    _items.removeWhere((t) => t.id == id);
    if (_items.isEmpty) _expanded = false;
    notifyListeners();
  }

  void clear() {
    for (final t in _timers.values) {
      t.cancel();
    }
    _timers.clear();
    _items.clear();
    _expanded = false;
    notifyListeners();
  }

  void _armTimer(GlassToastData toast) {
    _timers[toast.id]?.cancel();
    if (toast.duration != null && toast.type != GlassToastType.loading) {
      _timers[toast.id] = Timer(toast.duration!, () => dismiss(toast.id));
    }
  }

  @override
  void dispose() {
    for (final t in _timers.values) {
      t.cancel();
    }
    super.dispose();
  }
}

/// Placement side for [GlassToaster].
enum GlassToasterSide { top, bottom }

/// 19. **Arrive** — Stacked liquid glass toast region that piles notifications
/// behind the newest one and expands into a full list with `Show less` and
/// `Clear` glass controls when tapped.
class GlassToaster extends StatefulWidget {
  const GlassToaster({
    required this.controller,
    required this.child,
    this.side = GlassToasterSide.top,
    this.maxVisible = 3,
    this.offset = 16.0,
    this.title = 'Notifications',
    this.lessLabel = 'Show less',
    this.clearLabel = 'Clear',
    this.tint = 0.6,
    this.blur = 10.25,
    super.key,
  });

  final GlassToastController controller;
  final Widget child;
  final GlassToasterSide side;
  final int maxVisible;
  final double offset;
  final String? title;
  final String lessLabel;
  final String clearLabel;
  final double tint;
  final double blur;

  @override
  State<GlassToaster> createState() => _GlassToasterState();
}

class _GlassToasterState extends State<GlassToaster> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onUpdate);
  }

  @override
  void didUpdateWidget(covariant GlassToaster oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onUpdate);
      widget.controller.addListener(_onUpdate);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onUpdate);
    super.dispose();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.controller.items;
    final expanded = widget.controller.expanded;
    final visibleCount = expanded
        ? items.length
        : math.min(items.length, widget.maxVisible);
    final tokens = GlassTokens.of(context);
    final safe = MediaQuery.paddingOf(context);
    final topBase = safe.top + widget.offset;
    final bottomBase = safe.bottom + widget.offset;

    return Stack(
      children: [
        widget.child,
        if (items.isNotEmpty)
          Positioned(
            top: widget.side == GlassToasterSide.top ? topBase : null,
            bottom: widget.side == GlassToasterSide.bottom ? bottomBase : null,
            right: widget.offset,
            left: widget.offset,
            child: Align(
              alignment: widget.side == GlassToasterSide.top
                  ? Alignment.topRight
                  : Alignment.bottomRight,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (expanded && widget.side == GlassToasterSide.top)
                      _buildHeader(tokens),
                    if (expanded)
                      for (var i = 0; i < visibleCount; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        _GlassToastCard(
                          key: ValueKey(items[i].id),
                          toast: items[i],
                          tint: widget.tint,
                          blur: widget.blur,
                          onDismiss: () => widget.controller.dismiss(items[i].id),
                        ),
                      ]
                    else
                      GestureDetector(
                        onTap: items.length > 1
                            ? () => widget.controller.setExpanded(true)
                            : null,
                        child: SizedBox(
                          height: 76.0 + (visibleCount - 1) * 10.0,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              for (var i = visibleCount - 1; i >= 0; i--)
                                AnimatedPositioned(
                                  duration: const Duration(milliseconds: 360),
                                  curve: const Cubic(0.22, 1.0, 0.36, 1.0),
                                  top: widget.side == GlassToasterSide.top
                                      ? i * 10.0
                                      : null,
                                  bottom: widget.side == GlassToasterSide.bottom
                                      ? i * 10.0
                                      : null,
                                  left: i * 8.0,
                                  right: i * 8.0,
                                  child: Opacity(
                                    opacity: (1.0 - i * 0.12).clamp(0.4, 1.0),
                                    child: _GlassToastCard(
                                      key: ValueKey(items[i].id),
                                      toast: items[i],
                                      tint: widget.tint,
                                      blur: widget.blur,
                                      onDismiss: () =>
                                          widget.controller.dismiss(items[i].id),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    if (expanded && widget.side == GlassToasterSide.bottom)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: _buildHeader(tokens),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader(GlassTokens tokens) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          if (widget.title != null)
            Expanded(
              child: Text(
                widget.title!,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: tokens.text,
                ),
              ),
            ),
          GlassButton(
            size: GlassButtonSize.sm,
            label: widget.lessLabel,
            onPressed: () => widget.controller.setExpanded(false),
          ),
          const SizedBox(width: 8),
          GlassButton(
            size: GlassButtonSize.sm,
            label: widget.clearLabel,
            onPressed: widget.controller.clear,
          ),
        ],
      ),
    );
  }
}

class _GlassToastCard extends StatelessWidget {
  const _GlassToastCard({
    required this.toast,
    required this.tint,
    required this.blur,
    required this.onDismiss,
    super.key,
  });

  final GlassToastData toast;
  final double tint;
  final double blur;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    const radius = BorderRadius.all(Radius.circular(22));
    final iconWidget = toast.icon ?? _defaultIcon(toast.type, tokens);

    return Dismissible(
      key: ValueKey('dismiss-${toast.id}'),
      onDismissed: (_) => onDismiss(),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: Color(0x18000000),
              blurRadius: 28,
              offset: Offset(0, 10),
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
          padding: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                iconWidget,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        toast.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: tokens.text,
                        ),
                      ),
                      if (toast.description != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          toast.description!,
                          style: TextStyle(
                            fontSize: 13,
                            color: tokens.text.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (toast.actionLabel != null && toast.onAction != null) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: toast.onAction,
                    style: TextButton.styleFrom(
                      backgroundColor: tokens.text.withValues(alpha: 0.08),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      toast.actionLabel!,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: tokens.text,
                      ),
                    ),
                  ),
                ],
                IconButton(
                  onPressed: onDismiss,
                  iconSize: 16,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  icon: Icon(Icons.close_rounded, color: tokens.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _defaultIcon(GlassToastType type, GlassTokens tokens) {
    return switch (type) {
      GlassToastType.success =>
        const Icon(Icons.check_circle_rounded, color: Color(0xFF22C55E), size: 20),
      GlassToastType.error =>
        Icon(Icons.error_rounded, color: tokens.systemRed, size: 20),
      GlassToastType.warning =>
        const Icon(Icons.warning_rounded, color: Color(0xFFF59E0B), size: 20),
      GlassToastType.loading => SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(tokens.accent),
          ),
        ),
      GlassToastType.info =>
        Icon(Icons.info_rounded, color: tokens.accent, size: 20),
    };
  }
}
