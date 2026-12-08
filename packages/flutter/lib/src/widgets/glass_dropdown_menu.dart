import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import '../engine/spring.dart';
import 'glass_layer.dart';
import 'glass_popup.dart';

/// Menu entry for [GlassDropdownMenu] and [GlassMenu].
abstract class GlassMenuEntry {
  const GlassMenuEntry();
}

class GlassMenuAction extends GlassMenuEntry {
  const GlassMenuAction({
    required this.label,
    required this.onSelect,
    this.icon,
    this.shortcut,
    this.destructive = false,
    this.disabled = false,
  });

  final String label;
  final VoidCallback onSelect;
  final Widget? icon;
  final String? shortcut;
  final bool destructive;
  final bool disabled;
}

class GlassMenuDivider extends GlassMenuEntry {
  const GlassMenuDivider();
}

/// 12. **Open** — A dropdown menu whose list swells out of its control on a
/// liquid glass neck (or morphs over the control when `over` is enabled).
class GlassDropdownMenu extends StatefulWidget {
  const GlassDropdownMenu({
    required this.items,
    required this.triggerLabel,
    this.triggerIcon,
    this.over = false,
    this.from = GlassPopupFrom.top,
    this.tempo,
    this.disabled = false,
    super.key,
  });

  final List<GlassMenuEntry> items;
  final String triggerLabel;
  final Widget? triggerIcon;
  final bool over;
  final GlassPopupFrom from;
  final GlassTempo? tempo;
  final bool disabled;

  @override
  State<GlassDropdownMenu> createState() => _GlassDropdownMenuState();
}

class _GlassDropdownMenuState extends State<GlassDropdownMenu> {
  late final GlassPopupController _popup = GlassPopupController(
    opening: widget.over ? GlassPopupOpening.morph : GlassPopupOpening.stretch,
    from: widget.from,
    tempo: widget.tempo,
  );

  @override
  void dispose() {
    _popup.dispose();
    super.dispose();
  }

  void _open() {
    if (widget.disabled) return;
    _popup.open(
      context,
      offset: widget.over ? Offset.zero : const Offset(0, 12),
      builder: (ctx, _, close) {
        final tokens = GlassTokens.of(ctx);
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final entry in widget.items)
                switch (entry) {
                  GlassMenuDivider() => Container(
                      height: 1,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      color: tokens.text.withValues(alpha: 0.15),
                    ),
                  GlassMenuAction() => _DropdownItemRow(
                      item: entry,
                      tokens: tokens,
                      onTap: () {
                        close();
                        entry.onSelect();
                      },
                    ),
                  _ => const SizedBox.shrink(),
                },
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return Opacity(
      opacity: widget.disabled ? 0.45 : 1.0,
      child: GlassPopupAnchor(
        controller: _popup,
        child: GlassLayer(
          material: GlassMaterial.clear,
          swell: !widget.disabled,
          pull: !widget.disabled,
          onTap: widget.disabled ? null : _open,
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.triggerIcon != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(size: 16, color: tokens.text),
                    child: widget.triggerIcon!,
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  widget.triggerLabel,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: tokens.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DropdownItemRow extends StatelessWidget {
  const _DropdownItemRow({
    required this.item,
    required this.tokens,
    required this.onTap,
  });

  final GlassMenuAction item;
  final GlassTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = item.destructive ? tokens.systemRed : tokens.text;
    return Opacity(
      opacity: item.disabled ? 0.4 : 1.0,
      child: InkWell(
        onTap: item.disabled ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              if (item.icon != null) ...[
                IconTheme.merge(
                  data: IconThemeData(size: 16, color: fg),
                  child: item.icon!,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: fg,
                  ),
                ),
              ),
              if (item.shortcut != null)
                Text(
                  item.shortcut!,
                  style: TextStyle(
                    fontSize: 12,
                    color: tokens.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
