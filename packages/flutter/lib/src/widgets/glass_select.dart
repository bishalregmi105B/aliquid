import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import '../engine/spring.dart';
import 'glass_layer.dart';
import 'glass_popup.dart';

/// Option item for [GlassSelect].
@immutable
class GlassSelectOption<T> {
  const GlassSelectOption({
    required this.value,
    required this.label,
    this.disabled = false,
  });

  final T value;
  final String label;
  final bool disabled;
}

/// 10. **Stretch** — A select control whose list swells out of its trigger
/// on a thinning liquid glass neck and snaps open.
class GlassSelect<T> extends StatefulWidget {
  const GlassSelect({
    required this.options,
    required this.onChanged,
    this.value,
    this.label,
    this.placeholder = 'Select an option',
    this.disabled = false,
    this.tempo,
    this.width = 256,
    super.key,
  });

  final List<GlassSelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final T? value;
  final String? label;
  final String placeholder;
  final bool disabled;
  final GlassTempo? tempo;
  final double width;

  @override
  State<GlassSelect<T>> createState() => _GlassSelectState<T>();
}

class _GlassSelectState<T> extends State<GlassSelect<T>> {
  late final GlassPopupController _popup = GlassPopupController(
    opening: GlassPopupOpening.stretch,
    matchWidth: true,
    tempo: widget.tempo,
  );

  @override
  void dispose() {
    _popup.dispose();
    super.dispose();
  }

  String get _selectedLabel {
    for (final o in widget.options) {
      if (o.value == widget.value) return o.label;
    }
    return widget.placeholder;
  }

  void _openMenu() {
    if (widget.disabled) return;
    _popup.open(
      context,
      offset: const Offset(0, 12),
      builder: (ctx, anim, close) {
        final tokens = GlassTokens.of(ctx);
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < widget.options.length; i++)
                _SelectRow(
                  option: widget.options[i],
                  selected: widget.options[i].value == widget.value,
                  tokens: tokens,
                  onTap: () {
                    widget.onChanged(widget.options[i].value);
                    close();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final hasSelection =
        widget.options.any((o) => o.value == widget.value);

    return SizedBox(
      width: widget.width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.label != null) ...[
            Text(
              widget.label!,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: tokens.text,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Opacity(
            opacity: widget.disabled ? 0.45 : 1.0,
            child: GlassPopupAnchor(
              controller: _popup,
              child: GlassLayer(
                material: GlassMaterial.clear,
                swell: !widget.disabled,
                pull: !widget.disabled,
                onTap: widget.disabled ? null : _openMenu,
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.only(left: 20, right: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _selectedLabel,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: hasSelection ? tokens.text : tokens.textMuted,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: tokens.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectRow<T> extends StatelessWidget {
  const _SelectRow({
    required this.option,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final GlassSelectOption<T> option;
  final bool selected;
  final GlassTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: option.disabled ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: selected
              ? tokens.text.withValues(alpha: 0.08)
              : Colors.transparent,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                option.label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: option.disabled
                      ? tokens.textMuted.withValues(alpha: 0.4)
                      : tokens.text,
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check_rounded, size: 16, color: tokens.accent),
          ],
        ),
      ),
    );
  }
}
