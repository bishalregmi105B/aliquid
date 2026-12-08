import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import 'glass_checkbox.dart';
import 'glass_layer.dart';
import 'glass_switch.dart';

/// General-purpose Liquid Glass container with configurable shape, tint,
/// blur, constraints, alignment, and custom optical parameters.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    required this.child,
    this.width,
    this.height,
    this.constraints,
    this.alignment,
    this.padding,
    this.margin,
    this.borderRadius,
    this.material,
    this.tint,
    this.blur,
    this.color,
    this.optics,
    this.swell,
    this.pull,
    this.cohesion = false,
    this.clipBehavior = Clip.none,
    this.onTap,
    super.key,
  });

  final Widget child;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final AlignmentGeometry? alignment;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final GlassMaterial? material;
  final double? tint;
  final double? blur;
  final Color? color;
  final GlassOptics? optics;
  final bool? swell;
  final bool? pull;
  final bool cohesion;
  final Clip clipBehavior;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = GlassTheme.maybeOf(context);
    final resolvedRadius =
        borderRadius ?? theme?.defaultBorderRadius ?? const BorderRadius.all(Radius.circular(20));

    Widget inner = GlassLayer(
      material: material ?? theme?.defaultMaterial ?? GlassMaterial.clear,
      tint: tint ?? theme?.defaultTint ?? 0.68,
      blur: blur ?? theme?.defaultBlur ?? 8.0,
      color: color,
      borderRadius: resolvedRadius,
      swell: swell ?? (onTap != null),
      pull: pull ?? (onTap != null),
      isButton: onTap != null,
      cohesion: cohesion,
      optics: GlassPresets.pane.merge(theme?.defaultOptics).merge(optics),
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        constraints: constraints,
        alignment: alignment,
        clipBehavior: clipBehavior,
        padding: padding,
        child: child,
      ),
    );
    if (margin != null) inner = Padding(padding: margin!, child: inner);
    return inner;
  }
}

/// Circular or squircle Liquid Glass avatar with optional online status dot.
class GlassAvatar extends StatelessWidget {
  const GlassAvatar({
    this.image,
    this.initials,
    this.icon,
    this.size = 44.0,
    this.statusColor,
    this.backgroundColor,
    super.key,
  });

  final ImageProvider? image;
  final String? initials;
  final Widget? icon;
  final double size;
  final Color? statusColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GlassLayer(
          material: GlassMaterial.clear,
          tint: 0.65,
          blur: 6.0,
          color: backgroundColor,
          borderRadius: BorderRadius.circular(size * 0.5),
          swell: false,
          pull: false,
          isButton: false,
          optics: GlassPresets.pane,
          padding: const EdgeInsets.all(8),
          child: SizedBox(
            width: size,
            height: size,
            child: ClipOval(
              child: image != null
                  ? Image(image: image!, fit: BoxFit.cover)
                  : Center(
                      child: initials != null
                          ? Text(
                              initials!,
                              style: TextStyle(
                                fontSize: size * 0.36,
                                fontWeight: FontWeight.w700,
                                color: tokens.text,
                              ),
                            )
                          : IconTheme.merge(
                              data: IconThemeData(
                                size: size * 0.5,
                                color: tokens.text,
                              ),
                              child: icon ?? const Icon(Icons.person_rounded),
                            ),
                    ),
            ),
          ),
        ),
        if (statusColor != null)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.28,
              height: size * 0.28,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

/// Interactive Liquid Glass chip supporting action, filter/choice selection,
/// and optional trailing delete action.
class GlassChip extends StatelessWidget {
  const GlassChip({
    required this.label,
    this.avatar,
    this.selected = false,
    this.onPressed,
    this.onDeleted,
    this.color,
    super.key,
  });

  final String label;
  final Widget? avatar;
  final bool selected;
  final VoidCallback? onPressed;
  final VoidCallback? onDeleted;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final accent = color ?? tokens.accent;
    final fg = selected ? Colors.white : tokens.text;

    return GlassLayer(
      material: selected ? GlassMaterial.tinted : GlassMaterial.clear,
      color: selected ? accent : null,
      tint: 0.65,
      blur: 4.0,
      cohesion: false,
      onTap: onPressed,
      child: Container(
        height: 32,
        padding: EdgeInsets.only(
          left: avatar != null ? 8 : 14,
          right: onDeleted != null ? 8 : 14,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (avatar != null) ...[
              IconTheme.merge(
                data: IconThemeData(size: 16, color: fg),
                child: avatar!,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
            if (onDeleted != null) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onDeleted,
                child: Icon(Icons.close_rounded, size: 15, color: fg),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Subtle hairline divider matching iOS 26 grouped glass surfaces.
class GlassDivider extends StatelessWidget {
  const GlassDivider({
    this.vertical = false,
    this.thickness = 0.6,
    this.indent = 0.0,
    this.endIndent = 0.0,
    this.label,
    super.key,
  });

  final bool vertical;
  final double thickness;
  final double indent;
  final double endIndent;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final lineColor = tokens.text.withValues(alpha: 0.12);

    if (vertical) {
      return Container(
        width: thickness,
        margin: EdgeInsets.only(top: indent, bottom: endIndent),
        color: lineColor,
      );
    }

    if (label != null) {
      return Padding(
        padding: EdgeInsets.only(left: indent, right: endIndent),
        child: Row(
          children: [
            Expanded(child: Container(height: thickness, color: lineColor)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                label!,
                style: TextStyle(fontSize: 12, color: tokens.textMuted),
              ),
            ),
            Expanded(child: Container(height: thickness, color: lineColor)),
          ],
        ),
      );
    }

    return Container(
      height: thickness,
      margin: EdgeInsets.only(left: indent, right: endIndent),
      color: lineColor,
    );
  }
}

/// iOS Settings-style grouped Liquid Glass section holding tiles separated
/// by hairline dividers.
class GlassGroupedSection extends StatelessWidget {
  const GlassGroupedSection({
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
        GlassLayer(
          material: GlassMaterial.clear,
          tint: 0.72,
          blur: 9.0,
          borderRadius: BorderRadius.circular(24),
          swell: false,
          pull: false,
          isButton: false,
          optics: GlassPresets.pane,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const GlassDivider(indent: 16),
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

/// Liquid Glass list row (`ListTile` / `CupertinoListTile` equivalent).
class GlassListTile extends StatelessWidget {
  const GlassListTile({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.showChevron = false,
    super.key,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (leading != null) ...[
              IconTheme.merge(
                data: IconThemeData(size: 22, color: tokens.accent),
                child: leading!,
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  DefaultTextStyle.merge(
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: tokens.text,
                    ),
                    child: title,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    DefaultTextStyle.merge(
                      style: TextStyle(fontSize: 13, color: tokens.textMuted),
                      child: subtitle!,
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) trailing!,
            if (showChevron) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: tokens.textMuted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Convenience [GlassListTile] with a built-in [GlassSwitch].
class GlassSwitchListTile extends StatelessWidget {
  const GlassSwitchListTile({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.leading,
    super.key,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GlassListTile(
      title: title,
      subtitle: subtitle,
      leading: leading,
      onTap: () => onChanged(!value),
      trailing: GlassSwitch(
        value: value,
        onChanged: onChanged,
        size: GlassSwitchSize.sm,
      ),
    );
  }
}

/// Convenience [GlassListTile] with a built-in [GlassCheckbox].
class GlassCheckboxListTile extends StatelessWidget {
  const GlassCheckboxListTile({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.leading,
    super.key,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GlassListTile(
      title: title,
      subtitle: subtitle,
      leading: leading,
      onTap: () => onChanged(!value),
      trailing: GlassCheckbox(
        checked: value,
        onChanged: onChanged,
      ),
    );
  }
}

/// Entry for [GlassTimeline].
@immutable
class GlassTimelineItem {
  const GlassTimelineItem({
    required this.title,
    this.subtitle,
    this.timestamp,
    this.icon,
    this.completed = false,
  });

  final String title;
  final String? subtitle;
  final String? timestamp;
  final Widget? icon;
  final bool completed;
}

/// Vertical Liquid Glass timeline component.
class GlassTimeline extends StatelessWidget {
  const GlassTimeline({required this.items, super.key});

  final List<GlassTimelineItem> items;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: items[i].completed
                            ? tokens.accent
                            : tokens.text.withValues(alpha: 0.12),
                      ),
                      child: Center(
                        child: IconTheme.merge(
                          data: IconThemeData(
                            size: 14,
                            color: items[i].completed
                                ? Colors.white
                                : tokens.text,
                          ),
                          child: items[i].icon ??
                              Icon(
                                items[i].completed
                                    ? Icons.check_rounded
                                    : Icons.circle,
                                size: items[i].completed ? 14 : 8,
                              ),
                        ),
                      ),
                    ),
                    if (i < items.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: tokens.text.withValues(alpha: 0.14),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: GlassContainer(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  items[i].title,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: tokens.text,
                                  ),
                                ),
                              ),
                              if (items[i].timestamp != null)
                                Text(
                                  items[i].timestamp!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: tokens.textMuted,
                                  ),
                                ),
                            ],
                          ),
                          if (items[i].subtitle != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              items[i].subtitle!,
                              style: TextStyle(
                                fontSize: 13,
                                color: tokens.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Step item for [GlassStepper].
@immutable
class GlassStepData {
  const GlassStepData({
    required this.title,
    this.subtitle,
    required this.content,
  });

  final String title;
  final String? subtitle;
  final Widget content;
}

/// Multi-step Liquid Glass wizard (`Stepper` replacement).
class GlassStepper extends StatelessWidget {
  const GlassStepper({
    required this.steps,
    required this.currentStep,
    required this.onStepTapped,
    this.onContinue,
    this.onCancel,
    super.key,
  });

  final List<GlassStepData> steps;
  final int currentStep;
  final ValueChanged<int> onStepTapped;
  final VoidCallback? onContinue;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      color: i <= currentStep
                          ? tokens.accent
                          : tokens.text.withValues(alpha: 0.14),
                    ),
                  ),
                GestureDetector(
                  onTap: () => onStepTapped(i),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i <= currentStep
                              ? tokens.accent
                              : tokens.text.withValues(alpha: 0.12),
                        ),
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: i <= currentStep
                                ? Colors.white
                                : tokens.text,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        steps[i].title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: i == currentStep
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: i == currentStep
                              ? tokens.text
                              : tokens.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          if (currentStep >= 0 && currentStep < steps.length)
            steps[currentStep].content,
          if (onContinue != null || onCancel != null) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onCancel != null)
                  TextButton(onPressed: onCancel, child: const Text('Back')),
                if (onContinue != null) ...[
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: onContinue,
                    style: FilledButton.styleFrom(
                      backgroundColor: tokens.accent,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      currentStep == steps.length - 1 ? 'Finish' : 'Continue',
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Column definition for [GlassDataTable].
@immutable
class GlassDataColumn {
  const GlassDataColumn({required this.label, this.numeric = false});
  final String label;
  final bool numeric;
}

/// Liquid Glass data table (`DataTable` replacement).
class GlassDataTable extends StatelessWidget {
  const GlassDataTable({
    required this.columns,
    required this.rows,
    this.onRowTap,
    super.key,
  });

  final List<GlassDataColumn> columns;
  final List<List<Widget>> rows;
  final ValueChanged<int>? onRowTap;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassContainer(
      padding: const EdgeInsets.all(8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingTextStyle: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: tokens.text,
          ),
          dataTextStyle: TextStyle(
            fontSize: 14,
            color: tokens.text,
          ),
          columns: [
            for (final c in columns)
              DataColumn(label: Text(c.label), numeric: c.numeric),
          ],
          rows: [
            for (var r = 0; r < rows.length; r++)
              DataRow(
                onSelectChanged:
                    onRowTap == null ? null : (_) => onRowTap!(r),
                cells: [
                  for (final cell in rows[r]) DataCell(cell),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal Liquid Glass carousel with an integrated [GlassPageControl] pill.
class GlassCarousel extends StatefulWidget {
  const GlassCarousel({
    required this.items,
    this.height = 180.0,
    this.viewportFraction = 0.86,
    super.key,
  });

  final List<Widget> items;
  final double height;
  final double viewportFraction;

  @override
  State<GlassCarousel> createState() => _GlassCarouselState();
}

class _GlassCarouselState extends State<GlassCarousel> {
  late final PageController _controller = PageController(
    viewportFraction: widget.viewportFraction,
  );
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.items.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: widget.items[index],
              );
            },
          ),
        ),
        if (widget.items.length > 1) ...[
          const SizedBox(height: 12),
          GlassPageControl(
            count: widget.items.length,
            currentIndex: _page,
            onPageSelected: (i) {
              _controller.animateToPage(
                i,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
              );
            },
          ),
        ],
      ],
    );
  }
}

/// iOS-style floating Liquid Glass page indicator dots (`UIPageControl`).
class GlassPageControl extends StatelessWidget {
  const GlassPageControl({
    required this.count,
    required this.currentIndex,
    this.onPageSelected,
    super.key,
  });

  final int count;
  final int currentIndex;
  final ValueChanged<int>? onPageSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassLayer(
      material: GlassMaterial.clear,
      tint: 0.65,
      blur: 8.0,
      swell: false,
      pull: false,
      isButton: false,
      optics: GlassPresets.pane,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              GestureDetector(
                onTap: onPageSelected == null ? null : () => onPageSelected!(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == currentIndex ? 18 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: i == currentIndex
                        ? tokens.accent
                        : tokens.text.withValues(alpha: 0.28),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Data point for [GlassChart].
@immutable
class GlassChartPoint {
  const GlassChartPoint({required this.label, required this.value});
  final String label;
  final double value;
}

/// Minimalist Liquid Glass bar/sparkline chart card.
class GlassChart extends StatelessWidget {
  const GlassChart({
    required this.title,
    required this.points,
    this.color,
    this.height = 140.0,
    super.key,
  });

  final String title;
  final List<GlassChartPoint> points;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final accent = color ?? tokens.accent;
    final maxVal = points.fold<double>(
      1.0,
      (prev, p) => math.max(prev, p.value),
    );

    return GlassContainer(
      padding: const EdgeInsets.all(18),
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
          const SizedBox(height: 14),
          SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < points.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: (points[i].value / maxVal)
                                  .clamp(0.08, 1.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      accent,
                                      accent.withValues(alpha: 0.45),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          points[i].label,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: tokens.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Frosted Liquid Glass empty state placeholder card.
class GlassEmptyState extends StatelessWidget {
  const GlassEmptyState({
    required this.icon,
    required this.title,
    this.description,
    this.action,
    super.key,
  });

  final Widget icon;
  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassContainer(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tokens.text.withValues(alpha: 0.08),
            ),
            child: IconTheme.merge(
              data: IconThemeData(size: 28, color: tokens.accent),
              child: icon,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: tokens.text,
            ),
          ),
          if (description != null) ...[
            const SizedBox(height: 6),
            Text(
              description!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: tokens.textMuted),
            ),
          ],
          if (action != null) ...[
            const SizedBox(height: 18),
            action!,
          ],
        ],
      ),
    );
  }
}

/// Compact KPI / metric card inside Liquid Glass.
class GlassStatCard extends StatelessWidget {
  const GlassStatCard({
    required this.label,
    required this.value,
    this.delta,
    this.positive = true,
    this.icon,
    super.key,
  });

  final String label;
  final String value;
  final String? delta;
  final bool positive;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: tokens.textMuted,
                  ),
                ),
              ),
              if (icon != null)
                IconTheme.merge(
                  data: IconThemeData(size: 18, color: tokens.accent),
                  child: icon!,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: tokens.text,
            ),
          ),
          if (delta != null) ...[
            const SizedBox(height: 4),
            Text(
              delta!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: positive ? const Color(0xFF22C55E) : tokens.systemRed,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
