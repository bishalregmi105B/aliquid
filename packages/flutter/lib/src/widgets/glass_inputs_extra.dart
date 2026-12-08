import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import 'glass_display.dart';
import 'glass_input.dart';
import 'glass_layer.dart';

/// Multiline frosted Liquid Glass text area (`TextFormField(maxLines: ...)`).
class GlassTextArea extends StatelessWidget {
  const GlassTextArea({
    this.controller,
    this.placeholder,
    this.label,
    this.minLines = 3,
    this.maxLines = 6,
    this.onChanged,
    super.key,
  });

  final TextEditingController? controller;
  final String? placeholder;
  final String? label;
  final int minLines;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: tokens.text,
            ),
          ),
          const SizedBox(height: 6),
        ],
        GlassLayer(
          material: GlassMaterial.clear,
          tint: 0.74,
          blur: 3.5,
          borderRadius: BorderRadius.circular(20),
          swell: false,
          pull: false,
          isButton: false,
          optics: GlassPresets.field,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: TextField(
              controller: controller,
              minLines: minLines,
              maxLines: maxLines,
              onChanged: onChanged,
              style: TextStyle(fontSize: 15, color: tokens.text),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: placeholder,
                hintStyle: TextStyle(color: tokens.text.withValues(alpha: 0.5)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Password input built on [GlassInput] with an eye visibility toggle.
class GlassPasswordField extends StatefulWidget {
  const GlassPasswordField({
    this.controller,
    this.placeholder = 'Password',
    this.label,
    this.errorText,
    this.onChanged,
    super.key,
  });

  final TextEditingController? controller;
  final String placeholder;
  final String? label;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  State<GlassPasswordField> createState() => _GlassPasswordFieldState();
}

class _GlassPasswordFieldState extends State<GlassPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return GlassInput(
      controller: widget.controller,
      placeholder: widget.placeholder,
      label: widget.label,
      errorText: widget.errorText,
      obscureText: _obscure,
      clearable: false,
      start: const Icon(Icons.lock_outline_rounded),
      end: GestureDetector(
        onTap: () => setState(() => _obscure = !_obscure),
        child: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: 18,
        ),
      ),
      onChanged: widget.onChanged,
    );
  }
}

/// Numeric stepper capsule (`- 42 +`) inside one Liquid Glass body.
class GlassNumberInput extends StatelessWidget {
  const GlassNumberInput({
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 999,
    this.step = 1,
    this.label,
    super.key,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final int step;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: tokens.text,
            ),
          ),
          const SizedBox(height: 6),
        ],
        GlassLayer(
          material: GlassMaterial.clear,
          tint: 0.72,
          blur: 4.0,
          optics: GlassPresets.field,
          child: SizedBox(
            height: 40,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed:
                      value - step >= min ? () => onChanged(value - step) : null,
                  icon: const Icon(Icons.remove_rounded, size: 18),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    '$value',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: tokens.text,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                IconButton(
                  onPressed:
                      value + step <= max ? () => onChanged(value + step) : null,
                  icon: const Icon(Icons.add_rounded, size: 18),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Multi-cell Liquid Glass OTP / verification code input.
class GlassOtpInput extends StatefulWidget {
  const GlassOtpInput({
    this.length = 6,
    required this.onCompleted,
    super.key,
  });

  final int length;
  final ValueChanged<String> onCompleted;

  @override
  State<GlassOtpInput> createState() => _GlassOtpInputState();
}

class _GlassOtpInputState extends State<GlassOtpInput> {
  late final List<TextEditingController> _controllers = List.generate(
    widget.length,
    (_) => TextEditingController(),
  );
  late final List<FocusNode> _nodes = List.generate(
    widget.length,
    (_) => FocusNode(),
  );

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _handleChanged(int index, String val) {
    if (val.isNotEmpty && index < widget.length - 1) {
      _nodes[index + 1].requestFocus();
    } else if (val.isEmpty && index > 0) {
      _nodes[index - 1].requestFocus();
    }
    final code = _controllers.map((c) => c.text).join();
    if (code.length == widget.length) {
      widget.onCompleted(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < widget.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          GlassLayer(
            material: GlassMaterial.clear,
            tint: 0.74,
            blur: 3.5,
            borderRadius: BorderRadius.circular(14),
            swell: false,
            pull: false,
            isButton: false,
            optics: GlassPresets.field,
            padding: const EdgeInsets.all(8),
            child: SizedBox(
              width: 42,
              height: 48,
              child: Center(
                child: TextField(
                  controller: _controllers[i],
                  focusNode: _nodes[i],
                  maxLength: 1,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  onChanged: (v) => _handleChanged(i, v),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: tokens.text,
                  ),
                  decoration: const InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Interactive Liquid Glass tag / token input field.
class GlassTagInput extends StatefulWidget {
  const GlassTagInput({
    required this.tags,
    required this.onChanged,
    this.placeholder = 'Add tag…',
    super.key,
  });

  final List<String> tags;
  final ValueChanged<List<String>> onChanged;
  final String placeholder;

  @override
  State<GlassTagInput> createState() => _GlassTagInputState();
}

class _GlassTagInputState extends State<GlassTagInput> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _add(String raw) {
    final t = raw.trim();
    if (t.isEmpty || widget.tags.contains(t)) return;
    widget.onChanged([...widget.tags, t]);
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final tag in widget.tags)
            GlassChip(
              label: tag,
              selected: true,
              onDeleted: () => widget.onChanged(
                widget.tags.where((e) => e != tag).toList(),
              ),
            ),
          SizedBox(
            width: 120,
            child: TextField(
              controller: _ctrl,
              onSubmitted: _add,
              style: TextStyle(fontSize: 14, color: tokens.text),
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
    );
  }
}

/// Interactive Liquid Glass star rating bar.
class GlassRatingBar extends StatelessWidget {
  const GlassRatingBar({
    required this.rating,
    required this.onChanged,
    this.maxRating = 5,
    this.size = 28.0,
    this.activeColor = const Color(0xFFF59E0B),
    super.key,
  });

  final int rating;
  final ValueChanged<int> onChanged;
  final int maxRating;
  final double size;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassLayer(
      material: GlassMaterial.clear,
      tint: 0.65,
      blur: 6.0,
      swell: false,
      pull: false,
      isButton: false,
      optics: GlassPresets.pane,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= maxRating; i++)
              GestureDetector(
                onTap: () => onChanged(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Icon(
                    i <= rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: size,
                    color: i <= rating ? activeColor : tokens.textMuted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Liquid Glass color swatch picker with ring selection.
class GlassColorPicker extends StatelessWidget {
  const GlassColorPicker({
    required this.selectedColor,
    required this.onChanged,
    this.palette = const [
      Color(0xFF0088FF),
      Color(0xFFAF52DE),
      Color(0xFFFF383C),
      Color(0xFFF59E0B),
      Color(0xFF22C55E),
      Color(0xFF14B8A6),
      Color(0xFF1D1D1F),
    ],
    super.key,
  });

  final Color selectedColor;
  final ValueChanged<Color> onChanged;
  final List<Color> palette;

  @override
  Widget build(BuildContext context) {
    return GlassLayer(
      material: GlassMaterial.clear,
      tint: 0.65,
      blur: 8.0,
      swell: false,
      pull: false,
      isButton: false,
      optics: GlassPresets.pane,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in palette)
              GestureDetector(
                onTap: () => onChanged(c),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: c == selectedColor
                          ? Colors.white
                          : Colors.transparent,
                      width: 2.5,
                    ),
                    boxShadow: c == selectedColor
                        ? [
                            BoxShadow(
                              color: c.withValues(alpha: 0.55),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Interactive month-view Liquid Glass calendar date picker.
class GlassCalendarPicker extends StatefulWidget {
  const GlassCalendarPicker({
    required this.selectedDate,
    required this.onChanged,
    super.key,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onChanged;

  @override
  State<GlassCalendarPicker> createState() => _GlassCalendarPickerState();
}

class _GlassCalendarPickerState extends State<GlassCalendarPicker> {
  late DateTime _month =
      DateTime(widget.selectedDate.year, widget.selectedDate.month);

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final first = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leadingBlanks = first.weekday - 1;

    return GlassContainer(
      width: 310,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${_months[_month.month - 1]} ${_month.year}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: tokens.text,
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    constraints: const BoxConstraints.tightFor(
                      width: 34,
                      height: 34,
                    ),
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.chevron_left_rounded, size: 20),
                    onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1),
                    ),
                  ),
                  IconButton(
                    constraints: const BoxConstraints.tightFor(
                      width: 34,
                      height: 34,
                    ),
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.chevron_right_rounded, size: 20),
                    onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month + 1),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final w in _weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      w,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: tokens.textMuted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemCount: leadingBlanks + daysInMonth,
            itemBuilder: (context, idx) {
              if (idx < leadingBlanks) return const SizedBox.shrink();
              final day = idx - leadingBlanks + 1;
              final date = DateTime(_month.year, _month.month, day);
              final selected = date.year == widget.selectedDate.year &&
                  date.month == widget.selectedDate.month &&
                  date.day == widget.selectedDate.day;
              return GestureDetector(
                onTap: () => widget.onChanged(date),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? tokens.accent : Colors.transparent,
                  ),
                  child: Text(
                    '$day',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? Colors.white : tokens.text,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Cupertino-style grouped Liquid Glass form section.
class GlassFormSection extends StatelessWidget {
  const GlassFormSection({
    required this.children,
    this.header,
    this.footer,
    super.key,
  });

  final List<Widget> children;
  final String? header;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (header != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              header!.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
                color: tokens.textMuted,
              ),
            ),
          ),
        GlassContainer(
          borderRadius: BorderRadius.circular(24),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                children[i],
              ],
            ],
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              footer!,
              style: TextStyle(fontSize: 12, color: tokens.textMuted),
            ),
          ),
      ],
    );
  }
}

/// Single labeled row inside [GlassFormSection].
class GlassFormRow extends StatelessWidget {
  const GlassFormRow({
    required this.label,
    required this.child,
    this.stacked = false,
    super.key,
  });

  final String label;
  final Widget child;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    if (stacked) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: tokens.text,
              ),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 88, maxWidth: 112),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: tokens.text,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
