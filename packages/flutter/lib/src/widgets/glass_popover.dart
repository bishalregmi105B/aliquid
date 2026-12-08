import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import '../engine/spring.dart';
import 'glass_layer.dart';
import 'glass_popup.dart';

/// 13. **Unfold** — A small glass surface whose trigger button unfolds into
/// the popover content right where it stands (`GlassPopupOpening.morph`).
class GlassPopover extends StatefulWidget {
  const GlassPopover({
    required this.triggerLabel,
    required this.contentBuilder,
    this.triggerIcon,
    this.title,
    this.description,
    this.from = GlassPopupFrom.bottom,
    this.tempo,
    this.disabled = false,
    super.key,
  });

  final String triggerLabel;
  final Widget Function(BuildContext context, VoidCallback close) contentBuilder;
  final Widget? triggerIcon;
  final String? title;
  final String? description;
  final GlassPopupFrom from;
  final GlassTempo? tempo;
  final bool disabled;

  @override
  State<GlassPopover> createState() => _GlassPopoverState();
}

class _GlassPopoverState extends State<GlassPopover> {
  late final GlassPopupController _popup = GlassPopupController(
    opening: GlassPopupOpening.morph,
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
      offset: Offset.zero,
      builder: (ctx, _, close) {
        final tokens = GlassTokens.of(ctx);
        return Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.title != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    widget.title!,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: tokens.text,
                    ),
                  ),
                ),
              if (widget.description != null) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    widget.description!,
                    style: TextStyle(
                      fontSize: 14,
                      color: tokens.text.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
              if (widget.title != null || widget.description != null)
                const SizedBox(height: 12),
              widget.contentBuilder(ctx, close),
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
            height: 48,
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
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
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
