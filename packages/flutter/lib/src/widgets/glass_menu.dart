import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import '../engine/spring.dart';
import 'glass_dropdown_menu.dart';
import 'glass_layer.dart';
import 'glass_popup.dart';

/// Checkbox menu item for [GlassMenu].
class GlassMenuCheckbox extends GlassMenuEntry {
  const GlassMenuCheckbox({
    required this.label,
    required this.checked,
    required this.onChanged,
  });

  final String label;
  final bool checked;
  final ValueChanged<bool> onChanged;
}

/// Group label header inside [GlassMenu].
class GlassMenuHeading extends GlassMenuEntry {
  const GlassMenuHeading(this.title);
  final String title;
}

/// 14. **Grow** — A menu whose glass grows directly out of its trigger button
/// towards where the menu lies, supporting actions, checkboxes, headings,
/// shortcuts, and dividers.
class GlassMenu extends StatefulWidget {
  const GlassMenu({
    required this.items,
    required this.trigger,
    this.tempo,
    this.disabled = false,
    super.key,
  });

  final List<GlassMenuEntry> items;
  final Widget trigger;
  final GlassTempo? tempo;
  final bool disabled;

  @override
  State<GlassMenu> createState() => _GlassMenuState();
}

class _GlassMenuState extends State<GlassMenu> {
  late final GlassPopupController _popup = GlassPopupController(
    opening: GlassPopupOpening.grow,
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
      offset: const Offset(0, 8),
      builder: (ctx, _, close) {
        final tokens = GlassTokens.of(ctx);
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final entry in widget.items) _buildEntry(entry, tokens, close),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEntry(
    GlassMenuEntry entry,
    GlassTokens tokens,
    VoidCallback close,
  ) {
    switch (entry) {
      case GlassMenuDivider():
        return Container(
          height: 1,
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          color: tokens.text.withValues(alpha: 0.15),
        );
      case GlassMenuHeading():
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          child: Text(
            entry.title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: tokens.textMuted,
            ),
          ),
        );
      case GlassMenuCheckbox():
        return InkWell(
          onTap: () {
            entry.onChanged(!entry.checked);
            close();
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  child: entry.checked
                      ? Icon(Icons.check_rounded, size: 16, color: tokens.accent)
                      : null,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    entry.label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: tokens.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      case GlassMenuAction():
        final fg = entry.destructive ? tokens.systemRed : tokens.text;
        return Opacity(
          opacity: entry.disabled ? 0.4 : 1.0,
          child: InkWell(
            onTap: entry.disabled
                ? null
                : () {
                    close();
                    entry.onSelect();
                  },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  if (entry.icon != null) ...[
                    IconTheme.merge(
                      data: IconThemeData(size: 16, color: fg),
                      child: entry.icon!,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      entry.label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: fg,
                      ),
                    ),
                  ),
                  if (entry.shortcut != null)
                    Text(
                      entry.shortcut!,
                      style: TextStyle(fontSize: 12, color: tokens.textMuted),
                    ),
                ],
              ),
            ),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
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
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            alignment: Alignment.center,
            child: DefaultTextStyle.merge(
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: tokens.text,
              ),
              child: IconTheme.merge(
                data: IconThemeData(size: 18, color: tokens.text),
                child: widget.trigger,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
