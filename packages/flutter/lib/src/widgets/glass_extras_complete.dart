import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../engine/glass_optics.dart';
import 'glass_badge.dart';
import 'glass_button.dart';
import 'glass_card.dart';
import 'glass_display.dart';
import 'glass_dropdown_menu.dart';
import 'glass_inputs_extra.dart';
import 'glass_navigation.dart';

/// Semantic tone used by [GlassStatusPill] and [GlassCallout].
enum GlassStatusTone { info, success, warning, danger, neutral }

/// Pin a small notification count or indicator dot to the corner of [child]
/// (Material `Badge` replacement with translucent glass rim).
class GlassBadgeOverlay extends StatelessWidget {
  const GlassBadgeOverlay({
    required this.child,
    this.label,
    this.count,
    this.showZero = false,
    this.isDot = false,
    this.color,
    this.alignment = AlignmentDirectional.topEnd,
    this.offset = const Offset(4, -4),
    super.key,
  });

  final Widget child;
  final String? label;
  final int? count;
  final bool showZero;
  final bool isDot;
  final Color? color;
  final AlignmentGeometry alignment;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final effectiveLabel = label ??
        (count != null && (count! > 0 || showZero)
            ? (count! > 99 ? '99+' : '$count')
            : null);
    final visible = isDot || effectiveLabel != null;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (visible)
          Positioned.fill(
            child: Align(
              alignment: alignment,
              child: Transform.translate(
                offset: offset,
                child: Container(
                  constraints: BoxConstraints(
                    minWidth: isDot ? 9 : 18,
                    minHeight: isDot ? 9 : 18,
                  ),
                  padding: isDot
                      ? EdgeInsets.zero
                      : const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: color ?? tokens.systemRed,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.75),
                      width: 1.2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x28000000),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: isDot
                      ? null
                      : Text(
                          effectiveLabel!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Live status pill with an optional pulsing status indicator dot.
class GlassStatusPill extends StatefulWidget {
  const GlassStatusPill({
    required this.label,
    this.tone = GlassStatusTone.success,
    this.pulse = true,
    this.color,
    super.key,
  });

  final String label;
  final GlassStatusTone tone;
  final bool pulse;
  final Color? color;

  @override
  State<GlassStatusPill> createState() => _GlassStatusPillState();
}

class _GlassStatusPillState extends State<GlassStatusPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.pulse) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant GlassStatusPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulse && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if (!widget.pulse && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final dotColor = widget.color ??
        switch (widget.tone) {
          GlassStatusTone.info => tokens.accent,
          GlassStatusTone.success => const Color(0xFF22C55E),
          GlassStatusTone.warning => const Color(0xFFF59E0B),
          GlassStatusTone.danger => tokens.systemRed,
          GlassStatusTone.neutral => tokens.textMuted,
        };

    return GlassContainer(
      borderRadius: BorderRadius.circular(999),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      tint: 0.65,
      blur: 6,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _ctrl,
            builder: (_, child) => Transform.scale(
              scale: widget.pulse ? (0.85 + 0.3 * _ctrl.value) : 1.0,
              child: child,
            ),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dotColor,
                boxShadow: [
                  BoxShadow(
                    color: dotColor.withValues(alpha: 0.55),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 7),
          Text(
            widget.label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: tokens.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// Inline Liquid Glass callout card for info, warning, success, or error states.
class GlassCallout extends StatelessWidget {
  const GlassCallout({
    required this.title,
    this.description,
    this.tone = GlassStatusTone.info,
    this.icon,
    this.action,
    super.key,
  });

  final String title;
  final String? description;
  final GlassStatusTone tone;
  final Widget? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final (accent, defaultIcon) = switch (tone) {
      GlassStatusTone.info => (tokens.accent, Icons.info_outline_rounded),
      GlassStatusTone.success => (
          const Color(0xFF22C55E),
          Icons.check_circle_outline_rounded
        ),
      GlassStatusTone.warning => (
          const Color(0xFFF59E0B),
          Icons.warning_amber_rounded
        ),
      GlassStatusTone.danger => (
          tokens.systemRed,
          Icons.error_outline_rounded
        ),
      GlassStatusTone.neutral => (
          tokens.textMuted,
          Icons.lightbulb_outline_rounded
        ),
    };

    return GlassContainer(
      borderRadius: BorderRadius.circular(20),
      color: accent.withValues(alpha: 0.14),
      tint: 0.55,
      blur: 8,
      optics: GlassOptics(
        borderColor: accent,
        borderAlpha: 0.35,
        borderWidth: 1.1,
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTheme.merge(
            data: IconThemeData(size: 20, color: accent),
            child: icon ?? Icon(defaultIcon),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: tokens.text,
                  ),
                ),
                if (description != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    description!,
                    style: TextStyle(fontSize: 13, color: tokens.textMuted),
                  ),
                ],
                if (action != null) ...[
                  const SizedBox(height: 8),
                  action!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lightweight single collapsible row (`ExpansionTile` replacement).
class GlassExpansionTile extends StatefulWidget {
  const GlassExpansionTile({
    required this.title,
    required this.children,
    this.subtitle,
    this.leading,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    super.key,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final List<Widget> children;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onExpansionChanged;

  @override
  State<GlassExpansionTile> createState() => _GlassExpansionTileState();
}

class _GlassExpansionTileState extends State<GlassExpansionTile> {
  late bool _expanded = widget.initiallyExpanded;

  void _toggle() {
    setState(() => _expanded = !_expanded);
    widget.onExpansionChanged?.call(_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassContainer(
      borderRadius: BorderRadius.circular(20),
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassListTile(
            leading: widget.leading,
            title: widget.title,
            subtitle: widget.subtitle,
            onTap: _toggle,
            trailing: AnimatedRotation(
              turns: _expanded ? 0.5 : 0.0,
              duration: const Duration(milliseconds: 220),
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: tokens.textMuted,
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: widget.children,
              ),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }
}

/// Action definition for [GlassSwipeAction].
class GlassSwipeActionItem {
  const GlassSwipeActionItem({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
  });

  final Widget icon;
  final String label;
  final VoidCallback onPressed;
  final Color? color;
}

/// iOS Mail/Messages style swipe-to-reveal action pills or swipe-to-dismiss card.
class GlassSwipeAction extends StatefulWidget {
  const GlassSwipeAction({
    required this.child,
    this.trailingActions = const [],
    this.onDismissed,
    super.key,
  });

  final Widget child;
  final List<GlassSwipeActionItem> trailingActions;
  final VoidCallback? onDismissed;

  @override
  State<GlassSwipeAction> createState() => _GlassSwipeActionState();
}

class _GlassSwipeActionState extends State<GlassSwipeAction> {
  double _dx = 0;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final actionExtent = widget.trailingActions.length * 64.0;
    if (widget.onDismissed != null) {
      return Dismissible(
        key: widget.key ?? UniqueKey(),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => widget.onDismissed!(),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: tokens.systemRed.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
        ),
        child: widget.child,
      );
    }

    return GestureDetector(
      onHorizontalDragUpdate: (d) {
        if (actionExtent <= 0) return;
        setState(() {
          _dx = (_dx + d.delta.dx).clamp(-actionExtent, 0.0);
        });
      },
      onHorizontalDragEnd: (_) {
        if (actionExtent <= 0) return;
        setState(() {
          _dx = _dx < -actionExtent * 0.45 ? -actionExtent : 0.0;
        });
      },
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          if (widget.trailingActions.isNotEmpty)
            Positioned.fill(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  for (final act in widget.trailingActions)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: GlassIconButton(
                        size: GlassButtonSize.md,
                        material: GlassMaterial.tinted,
                        color: act.color ?? tokens.accent,
                        icon: act.icon,
                        tooltip: act.label,
                        onPressed: () {
                          setState(() => _dx = 0);
                          act.onPressed();
                        },
                      ),
                    ),
                ],
              ),
            ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(_dx, 0, 0),
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

/// Overlapping stack of [GlassAvatar]s with an optional `+N` overflow pill.
class GlassAvatarGroup extends StatelessWidget {
  const GlassAvatarGroup({
    required this.avatars,
    this.maxVisible = 4,
    this.size = 38.0,
    super.key,
  });

  final List<GlassAvatar> avatars;
  final int maxVisible;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final shown = avatars.take(maxVisible).toList();
    final overflow = math.max(0, avatars.length - shown.length);
    final step = size * 0.68;
    final totalCount = shown.length + (overflow > 0 ? 1 : 0);

    return SizedBox(
      width: totalCount == 0 ? 0 : size + (totalCount - 1) * step,
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            Positioned(
              left: i * step,
              child: SizedBox(
                width: size,
                height: size,
                child: shown[i],
              ),
            ),
          if (overflow > 0)
            Positioned(
              left: shown.length * step,
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tokens.accent.withValues(alpha: 0.2),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.8),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  '+$overflow',
                  style: TextStyle(
                    fontSize: size * 0.34,
                    fontWeight: FontWeight.w700,
                    color: tokens.accent,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Monospaced Liquid Glass code snippet block with language tag & copy button.
class GlassCodeBlock extends StatefulWidget {
  const GlassCodeBlock({
    required this.code,
    this.language = 'dart',
    this.title,
    super.key,
  });

  final String code;
  final String language;
  final String? title;

  @override
  State<GlassCodeBlock> createState() => _GlassCodeBlockState();
}

class _GlassCodeBlockState extends State<GlassCodeBlock> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    setState(() => _copied = true);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              GlassBadge(widget.language),
              if (widget.title != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.title!,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, color: tokens.textMuted),
                  ),
                ),
              ] else
                const Spacer(),
              GlassTextButton(
                size: GlassButtonSize.sm,
                label: _copied ? 'Copied' : 'Copy',
                icon: Icon(
                  _copied ? Icons.check_rounded : Icons.copy_rounded,
                  size: 14,
                ),
                onPressed: _copy,
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SelectableText(
              widget.code,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12.5,
                height: 1.45,
                color: tokens.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Property entry for [GlassKeyValueList].
@immutable
class GlassPropertyItem {
  const GlassPropertyItem({
    required this.label,
    required this.value,
    this.copyable = false,
  });

  final String label;
  final String value;
  final bool copyable;
}

/// Inspector / metadata key-value card (`Descriptions` / Settings detail list).
class GlassKeyValueList extends StatelessWidget {
  const GlassKeyValueList({
    required this.items,
    this.header,
    super.key,
  });

  final List<GlassPropertyItem> items;
  final String? header;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassGroupedSection(
      header: header,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Text(
                  item.label,
                  style: TextStyle(fontSize: 13.5, color: tokens.textMuted),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.value,
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: tokens.text,
                    ),
                  ),
                ),
                if (item.copyable) ...[
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () =>
                        Clipboard.setData(ClipboardData(text: item.value)),
                    child: Icon(Icons.copy_rounded,
                        size: 14, color: tokens.accent),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// Multi-select Liquid Glass toggle pills (`ToggleButtons` replacement).
class GlassToggleButtons<T> extends StatelessWidget {
  const GlassToggleButtons({
    required this.options,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<({T value, String label, Widget? icon})> options;
  final Set<T> selected;
  final ValueChanged<Set<T>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final opt in options)
          GlassChip(
            label: opt.label,
            avatar: opt.icon,
            selected: selected.contains(opt.value),
            onPressed: () {
              final next = {...selected};
              if (next.contains(opt.value)) {
                next.remove(opt.value);
              } else {
                next.add(opt.value);
              }
              onChanged(next);
            },
          ),
      ],
    );
  }
}

/// Horizontal scrollable filter bar with active selection & optional reset chip.
class GlassFilterBar extends StatelessWidget {
  const GlassFilterBar({
    required this.filters,
    required this.selected,
    required this.onToggle,
    this.onClear,
    super.key,
  });

  final List<String> filters;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          if (selected.isNotEmpty && onClear != null) ...[
            GlassChip(
              label: 'Clear (${selected.length})',
              avatar: const Icon(Icons.close_rounded, size: 14),
              onPressed: onClear,
            ),
            const SizedBox(width: 8),
          ],
          for (var i = 0; i < filters.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            GlassChip(
              label: filters[i],
              selected: selected.contains(filters[i]),
              onPressed: () => onToggle(filters[i]),
            ),
          ],
        ],
      ),
    );
  }
}

/// Entry for [GlassSpeedDial].
class GlassSpeedDialAction {
  const GlassSpeedDialAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final Widget icon;
  final String label;
  final VoidCallback onPressed;
}

/// Expandable Liquid Glass floating speed dial fanning mini action pills.
class GlassSpeedDial extends StatefulWidget {
  const GlassSpeedDial({
    required this.actions,
    this.icon = const Icon(Icons.add_rounded),
    this.activeIcon = const Icon(Icons.close_rounded),
    super.key,
  });

  final List<GlassSpeedDialAction> actions;
  final Widget icon;
  final Widget activeIcon;

  @override
  State<GlassSpeedDial> createState() => _GlassSpeedDialState();
}

class _GlassSpeedDialState extends State<GlassSpeedDial> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_open)
          for (final act in widget.actions) ...[
            GlassButton(
              size: GlassButtonSize.sm,
              icon: act.icon,
              iconPosition: GlassButtonIconPosition.start,
              label: act.label,
              onPressed: () {
                setState(() => _open = false);
                act.onPressed();
              },
            ),
            const SizedBox(height: 8),
          ],
        GlassFloatingActionButton(
          icon: _open ? widget.activeIcon : widget.icon,
          onPressed: () => setState(() => _open = !_open),
        ),
      ],
    );
  }
}

/// Item for [GlassFloatingDock].
class GlassDockItem {
  const GlassDockItem({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.badgeCount,
  });

  final Widget icon;
  final String label;
  final VoidCallback onPressed;
  final int? badgeCount;
}

/// macOS / iPadOS-style Liquid Glass magnifying application dock.
class GlassFloatingDock extends StatelessWidget {
  const GlassFloatingDock({
    required this.items,
    this.selectedIndex,
    super.key,
  });

  final List<GlassDockItem> items;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassContainer(
      borderRadius: BorderRadius.circular(28),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      tint: 0.72,
      blur: 14,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Tooltip(
              message: items[i].label,
              child: GestureDetector(
                onTap: items[i].onPressed,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GlassBadgeOverlay(
                      count: items[i].badgeCount,
                      child: AnimatedScale(
                        scale: i == selectedIndex ? 1.14 : 1.0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutBack,
                        child: Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: i == selectedIndex
                                ? tokens.accent.withValues(alpha: 0.2)
                                : tokens.text.withValues(alpha: 0.08),
                          ),
                          child: IconTheme.merge(
                            data: IconThemeData(
                              size: 22,
                              color: i == selectedIndex
                                  ? tokens.accent
                                  : tokens.text,
                            ),
                            child: items[i].icon,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedOpacity(
                      opacity: i == selectedIndex ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 180),
                      child: Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: tokens.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Interactive Liquid Glass upload dropzone / file attachment card.
class GlassFileDropzone extends StatelessWidget {
  const GlassFileDropzone({
    required this.onPickPressed,
    this.title = 'Drop files or tap to upload',
    this.subtitle = 'PNG, JPG, PDF up to 25 MB',
    this.fileName,
    this.onClear,
    super.key,
  });

  final VoidCallback onPickPressed;
  final String title;
  final String subtitle;
  final String? fileName;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassContainer(
      onTap: onPickPressed,
      borderRadius: BorderRadius.circular(22),
      optics: GlassOptics(
        borderColor: tokens.accent,
        borderAlpha: 0.35,
        borderWidth: 1.4,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            fileName != null
                ? Icons.insert_drive_file_rounded
                : Icons.cloud_upload_outlined,
            size: 32,
            color: tokens.accent,
          ),
          const SizedBox(height: 10),
          Text(
            fileName ?? title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: tokens.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: tokens.textMuted),
          ),
          if (fileName != null && onClear != null) ...[
            const SizedBox(height: 10),
            GlassTextButton(
              size: GlassButtonSize.sm,
              label: 'Remove file',
              color: tokens.systemRed,
              onPressed: onClear,
            ),
          ],
        ],
      ),
    );
  }
}

/// Hero media card with overlaid frosted Liquid Glass bottom caption & badge.
class GlassImageCard extends StatelessWidget {
  const GlassImageCard({
    required this.media,
    required this.title,
    this.subtitle,
    this.badge,
    this.height = 190.0,
    this.onTap,
    super.key,
  });

  final Widget media;
  final String title;
  final String? subtitle;
  final Widget? badge;
  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              media,
              if (badge != null)
                Positioned(top: 12, right: 12, child: badge!),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: GlassContainer(
                  borderRadius: BorderRadius.circular(18),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  tint: 0.72,
                  blur: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: tokens.text,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: tokens.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// SaaS subscription/pricing Liquid Glass card with highlight badge & CTA.
class GlassPricingCard extends StatelessWidget {
  const GlassPricingCard({
    required this.plan,
    required this.price,
    required this.features,
    required this.ctaLabel,
    required this.onSelected,
    this.period = '/month',
    this.badge,
    this.highlighted = false,
    super.key,
  });

  final String plan;
  final String price;
  final String period;
  final List<String> features;
  final String ctaLabel;
  final VoidCallback onSelected;
  final String? badge;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassCard(
      borderRadius: BorderRadius.circular(26),
      optics: highlighted
          ? GlassOptics(
              borderColor: tokens.accent,
              borderAlpha: 0.55,
              borderWidth: 1.6,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                plan,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: tokens.text,
                ),
              ),
              const Spacer(),
              if (badge != null) GlassBadge(badge!),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                price,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: tokens.text,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                period,
                style: TextStyle(fontSize: 13.5, color: tokens.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final feat in features)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded,
                      size: 16, color: tokens.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      feat,
                      style: TextStyle(fontSize: 13.5, color: tokens.text),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          highlighted
              ? GlassFilledButton(label: ctaLabel, onPressed: onSelected)
              : GlassOutlinedButton(label: ctaLabel, onPressed: onSelected),
        ],
      ),
    );
  }
}

/// Responsive adaptive split pane layout for mobile, tablet, and desktop web.
class GlassSplitPane extends StatelessWidget {
  const GlassSplitPane({
    required this.sidebar,
    required this.detail,
    this.inspector,
    this.sidebarWidth = 260.0,
    this.inspectorWidth = 280.0,
    this.breakpoint = 720.0,
    super.key,
  });

  final Widget sidebar;
  final Widget detail;
  final Widget? inspector;
  final double sidebarWidth;
  final double inspectorWidth;
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          return detail;
        }
        return Row(
          crossAxisAlignment: constraints.hasBoundedHeight
              ? CrossAxisAlignment.stretch
              : CrossAxisAlignment.start,
          children: [
            SizedBox(width: sidebarWidth, child: sidebar),
            const SizedBox(width: 12),
            Expanded(child: detail),
            if (inspector != null && constraints.maxWidth >= 1060) ...[
              const SizedBox(width: 12),
              SizedBox(width: inspectorWidth, child: inspector!),
            ],
          ],
        );
      },
    );
  }
}

/// Side placement for [showGlassSideSheet].
enum GlassSideSheetSide { left, right }

/// Slide-over Liquid Glass side sheet / inspector drawer for web & tablet UIs.
Future<T?> showGlassSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  GlassSideSheetSide side = GlassSideSheetSide.right,
  double width = 340.0,
}) {
  final isRight = side == GlassSideSheetSide.right;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Side Sheet',
    barrierColor: Colors.black.withValues(alpha: 0.28),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (ctx, _, __) {
      return Align(
        alignment: isRight ? Alignment.centerRight : Alignment.centerLeft,
        child: Material(
          color: Colors.transparent,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: width,
                height: double.infinity,
                child: GlassCard(
                  borderRadius: BorderRadius.circular(28),
                  padding: const EdgeInsets.all(18),
                  child: builder(ctx),
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, anim, __, child) {
      final offset = Offset(isRight ? 1.0 - anim.value : anim.value - 1.0, 0);
      return FractionalTranslation(translation: offset, child: child);
    },
  );
}

/// iOS Maps-style persistent/draggable scrollable Liquid Glass sheet.
class GlassDraggableSheet extends StatelessWidget {
  const GlassDraggableSheet({
    required this.builder,
    this.initialChildSize = 0.35,
    this.minChildSize = 0.2,
    this.maxChildSize = 0.88,
    super.key,
  });

  final Widget Function(BuildContext context, ScrollController controller)
      builder;
  final double initialChildSize;
  final double minChildSize;
  final double maxChildSize;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return DraggableScrollableSheet(
      initialChildSize: initialChildSize,
      minChildSize: minChildSize,
      maxChildSize: maxChildSize,
      builder: (ctx, controller) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: GlassCard(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: tokens.text.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(child: builder(ctx, controller)),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Drag-to-reorder Liquid Glass card list (`ReorderableListView` wrapper).
class GlassReorderableList extends StatelessWidget {
  const GlassReorderableList({
    required this.children,
    required this.onReorder,
    super.key,
  });

  final List<Widget> children;
  final ReorderCallback onReorder;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ReorderableListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        onReorder: onReorder,
        children: children,
      ),
    );
  }
}

/// Compact Liquid Glass hour/minute & AM/PM time selector pill row.
class GlassTimePickerRow extends StatelessWidget {
  const GlassTimePickerRow({
    required this.time,
    required this.onChanged,
    this.label = 'Time',
    super.key,
  });

  final TimeOfDay time;
  final ValueChanged<TimeOfDay> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassFormRow(
      label: label,
      child: GlassButton(
        size: GlassButtonSize.sm,
        icon: const Icon(Icons.schedule_rounded, size: 16),
        iconPosition: GlassButtonIconPosition.start,
        label: time.format(context),
        onPressed: () async {
          final picked = await showTimePicker(
            context: context,
            initialTime: time,
          );
          if (picked != null) onChanged(picked);
        },
        optics: GlassOptics(tintColor: tokens.frostCenter),
      ),
    );
  }
}

/// iOS 17/26 compact pull-down glass pill button wrapping [GlassDropdownMenu].
class GlassPullDownButton extends StatelessWidget {
  const GlassPullDownButton({
    required this.label,
    required this.items,
    super.key,
  });

  final String label;
  final List<GlassMenuEntry> items;

  @override
  Widget build(BuildContext context) {
    return GlassDropdownMenu(
      triggerLabel: label,
      items: items,
    );
  }
}

/// Horizontal Liquid Glass step progress bar (`Step 2 of 4` + filled track).
class GlassStepIndicator extends StatelessWidget {
  const GlassStepIndicator({
    required this.currentStep,
    required this.totalSteps,
    this.label,
    super.key,
  });

  final int currentStep;
  final int totalSteps;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final safeTotal = math.max(1, totalSteps);
    final ratio = (currentStep.clamp(1, safeTotal)) / safeTotal;

    return GlassContainer(
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                label ?? 'Step $currentStep of $safeTotal',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: tokens.text,
                ),
              ),
              const Spacer(),
              Text(
                '${(ratio * 100).round()}%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: tokens.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              backgroundColor: tokens.text.withValues(alpha: 0.1),
              color: tokens.accent,
            ),
          ),
        ],
      ),
    );
  }
}
