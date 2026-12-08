import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import '../engine/spring.dart';
import 'glass_button.dart';
import 'glass_layer.dart';

/// Variant for [GlassAccordion].
enum GlassAccordionVariant {
  /// Pills that each expand in width and height into a frosted card.
  pills,

  /// A connected block of glass tiles that step apart with rounded corners
  /// when opened (`Skiper`-style bouncy height spring).
  tiles,
}

/// One item in a [GlassAccordion].
@immutable
class GlassAccordionItemData {
  const GlassAccordionItemData({
    required this.value,
    required this.title,
    required this.content,
    this.icon,
    this.disabled = false,
  });

  final String value;
  final String title;
  final Widget content;
  final Widget? icon;
  final bool disabled;
}

/// 18. **Expand** — An accordion of frosted liquid glass pills that grow into
/// cards (`pills`) or connected tiles that part to reveal answers (`tiles`).
class GlassAccordion extends StatefulWidget {
  const GlassAccordion({
    required this.items,
    this.variant = GlassAccordionVariant.pills,
    this.multiple = false,
    this.collapsible = true,
    this.initialOpen = const {},
    this.showControls = false,
    this.bounce = true,
    this.tint = 0.6,
    this.blur = 10.25,
    this.tempo,
    super.key,
  });

  final List<GlassAccordionItemData> items;
  final GlassAccordionVariant variant;
  final bool multiple;
  final bool collapsible;
  final Set<String> initialOpen;
  final bool showControls;
  final bool bounce;
  final double tint;
  final double blur;
  final GlassTempo? tempo;

  @override
  State<GlassAccordion> createState() => _GlassAccordionState();
}

class _GlassAccordionState extends State<GlassAccordion> {
  late Set<String> _open = {...widget.initialOpen};

  void _toggle(String value) {
    setState(() {
      if (_open.contains(value)) {
        if (widget.collapsible || _open.length > 1) {
          _open.remove(value);
        }
      } else {
        if (widget.multiple) {
          _open.add(value);
        } else {
          _open = {value};
        }
      }
    });
  }

  void _step(int offset) {
    if (_open.isEmpty) return;
    final current = _open.first;
    final idx = widget.items.indexWhere((i) => i.value == current);
    if (idx < 0) return;
    final nextIdx = (idx + offset).clamp(0, widget.items.length - 1);
    if (nextIdx != idx && !widget.items[nextIdx].disabled) {
      setState(() => _open = {widget.items[nextIdx].value});
    }
  }

  @override
  Widget build(BuildContext context) {
    final quick = (widget.tempo ?? GlassTempoController.current) == GlassTempo.quick;
    final tokens = GlassTokens.of(context);

    if (widget.variant == GlassAccordionVariant.tiles) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < widget.items.length; i++)
            _buildTile(i, tokens, quick),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < widget.items.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _buildPill(widget.items[i], tokens, quick),
        ],
        if (widget.showControls && _open.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassButton(
                size: GlassButtonSize.sm,
                icon: const Icon(Icons.keyboard_arrow_up_rounded),
                onPressed: () => _step(-1),
              ),
              const SizedBox(width: 8),
              GlassButton(
                size: GlassButtonSize.sm,
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                onPressed: () => _step(1),
              ),
              const SizedBox(width: 8),
              GlassButton(
                size: GlassButtonSize.sm,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => setState(() => _open.clear()),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildPill(
    GlassAccordionItemData item,
    GlassTokens tokens,
    bool quick,
  ) {
    final isOpen = _open.contains(item.value);
    final duration = Duration(milliseconds: quick ? 260 : 450);
    const curve = Cubic(0.645, 0.045, 0.355, 1.0);

    return GlassLayer(
      material: GlassMaterial.clear,
      tint: widget.tint,
      blur: widget.blur,
      borderRadius: BorderRadius.circular(28),
      swell: false,
      pull: false,
      isButton: false,
      optics: GlassPresets.pane,
      onTap: item.disabled || isOpen ? null : () => _toggle(item.value),
      child: AnimatedSize(
        duration: duration,
        curve: curve,
        alignment: Alignment.topLeft,
        child: isOpen
            ? Container(
                constraints: const BoxConstraints(maxWidth: 400),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: widget.collapsible
                          ? () => _toggle(item.value)
                          : null,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: tokens.text,
                            ),
                          ),
                          Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: tokens.textMuted,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    DefaultTextStyle.merge(
                      style: TextStyle(fontSize: 15, color: tokens.text),
                      child: item.content,
                    ),
                  ],
                ),
              )
            : Container(
                height: 56,
                padding: const EdgeInsets.only(left: 14, right: 28),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (item.icon != null) ...[
                      IconTheme.merge(
                        data: IconThemeData(size: 18, color: tokens.text),
                        child: item.icon!,
                      ),
                      const SizedBox(width: 12),
                    ] else ...[
                      Icon(
                        Icons.add_circle_outline_rounded,
                        size: 18,
                        color: tokens.textMuted,
                      ),
                      const SizedBox(width: 10),
                    ],
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: tokens.text,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildTile(int index, GlassTokens tokens, bool quick) {
    final item = widget.items[index];
    final isOpen = _open.contains(item.value);
    final prevOpen = index > 0 && _open.contains(widget.items[index - 1].value);
    final nextOpen = index < widget.items.length - 1 &&
        _open.contains(widget.items[index + 1].value);
    final isFirst = index == 0;
    final isLast = index == widget.items.length - 1;

    final topR = (isFirst || isOpen || prevOpen) ? 18.0 : 0.0;
    final bottomR = (isLast || isOpen || nextOpen) ? 18.0 : 0.0;
    final marginV = isOpen ? 10.0 : 0.0;

    final duration = Duration(milliseconds: quick ? 250 : 450);
    final curve = widget.bounce
        ? const Cubic(0.34, 1.32, 0.64, 1.0)
        : Curves.easeOutCubic;

    return AnimatedContainer(
      duration: duration,
      curve: curve,
      margin: EdgeInsets.symmetric(vertical: marginV),
      child: GlassLayer(
        material: GlassMaterial.clear,
        tint: widget.tint,
        blur: widget.blur,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(topR),
          bottom: Radius.circular(bottomR),
        ),
        swell: false,
        pull: false,
        isButton: false,
        optics: GlassPresets.pane,
        onTap: item.disabled ? null : () => _toggle(item.value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: tokens.text,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    duration: const Duration(milliseconds: 220),
                    turns: isOpen ? 0.5 : 0.0,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: tokens.textMuted,
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: duration,
                curve: curve,
                alignment: Alignment.topCenter,
                child: isOpen
                    ? Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: DefaultTextStyle.merge(
                          style: TextStyle(
                            fontSize: 15,
                            color: tokens.text.withValues(alpha: 0.78),
                          ),
                          child: item.content,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
