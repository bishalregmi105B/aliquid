import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../engine/glass_optics.dart';
import 'glass_button.dart';
import 'glass_layer.dart';

/// Navigation item for [GlassNavigationBar], [GlassNavigationRail], and
/// [GlassNavigationDrawer].
@immutable
class GlassNavDestination {
  const GlassNavDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.badge,
  });

  final Widget icon;
  final Widget? selectedIcon;
  final String label;
  final String? badge;
}

/// A Material + iOS 26 Liquid Glass [Scaffold] with full [Scaffold] API parity
/// (drawers, persistent footers, bottom sheet, keyboard inset behavior,
/// custom background layer) plus translucent floating glass chrome.
class GlassScaffold extends StatelessWidget {
  const GlassScaffold({
    required this.body,
    this.scaffoldKey,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.floatingActionButtonAnimator,
    this.persistentFooterButtons,
    this.persistentFooterAlignment = AlignmentDirectional.centerEnd,
    this.drawer,
    this.onDrawerChanged,
    this.endDrawer,
    this.onEndDrawerChanged,
    this.bottomSheet,
    this.backgroundColor,
    this.background,
    this.backgroundOverlayColor,
    this.resizeToAvoidBottomInset,
    this.primary = true,
    this.drawerDragStartBehavior = DragStartBehavior.start,
    this.extendBody = true,
    this.extendBodyBehindAppBar = true,
    this.drawerScrimColor,
    this.drawerEdgeDragWidth,
    this.drawerEnableOpenDragGesture = true,
    this.endDrawerEnableOpenDragGesture = true,
    this.restorationId,
    super.key,
  });

  final GlobalKey<ScaffoldState>? scaffoldKey;
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final FloatingActionButtonAnimator? floatingActionButtonAnimator;
  final List<Widget>? persistentFooterButtons;
  final AlignmentDirectional persistentFooterAlignment;
  final Widget? drawer;
  final DrawerCallback? onDrawerChanged;
  final Widget? endDrawer;
  final DrawerCallback? onEndDrawerChanged;
  final Widget? bottomSheet;
  final Color? backgroundColor;
  final Widget? background;
  final Color? backgroundOverlayColor;
  final bool? resizeToAvoidBottomInset;
  final bool primary;
  final DragStartBehavior drawerDragStartBehavior;
  final bool extendBody;
  final bool extendBodyBehindAppBar;
  final Color? drawerScrimColor;
  final double? drawerEdgeDragWidth;
  final bool drawerEnableOpenDragGesture;
  final bool endDrawerEnableOpenDragGesture;
  final String? restorationId;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: backgroundColor ?? tokens.surface,
      primary: primary,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      extendBody: extendBody,
      extendBodyBehindAppBar: extendBodyBehindAppBar,
      appBar: appBar,
      drawer: drawer,
      onDrawerChanged: onDrawerChanged,
      endDrawer: endDrawer,
      onEndDrawerChanged: onEndDrawerChanged,
      drawerDragStartBehavior: drawerDragStartBehavior,
      drawerScrimColor: drawerScrimColor,
      drawerEdgeDragWidth: drawerEdgeDragWidth,
      drawerEnableOpenDragGesture: drawerEnableOpenDragGesture,
      endDrawerEnableOpenDragGesture: endDrawerEnableOpenDragGesture,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      floatingActionButtonAnimator: floatingActionButtonAnimator,
      persistentFooterButtons: persistentFooterButtons,
      persistentFooterAlignment: persistentFooterAlignment,
      bottomSheet: bottomSheet,
      bottomNavigationBar: bottomNavigationBar,
      restorationId: restorationId,
      body: background == null
          ? body
          : Stack(
              children: [
                Positioned.fill(child: background!),
                if (backgroundOverlayColor != null)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ColoredBox(color: backgroundOverlayColor!),
                    ),
                  ),
                Positioned.fill(child: body),
              ],
            ),
    );
  }
}

/// Translucent iOS 26 Liquid Glass top app bar (`AppBar` replacement) with
/// full Material customization hooks (`optics`, `borderRadius`, `margin`, etc.).
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassAppBar({
    this.title,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.centerTitle = true,
    this.automaticallyImplyLeading = true,
    this.leadingWidth,
    this.titleSpacing,
    this.height = 56.0,
    this.material = GlassMaterial.clear,
    this.tint = 0.72,
    this.blur = 10.0,
    this.color,
    this.borderRadius,
    this.margin,
    this.optics,
    this.floating = true,
    super.key,
  });

  final Widget? title;
  final Widget? leading;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;
  final bool centerTitle;
  final bool automaticallyImplyLeading;
  final double? leadingWidth;
  final double? titleSpacing;
  final double height;
  final GlassMaterial material;
  final double tint;
  final double blur;
  final Color? color;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? margin;
  final GlassOptics? optics;
  final bool floating;

  @override
  Size get preferredSize =>
      Size.fromHeight(height + (bottom?.preferredSize.height ?? 0.0) + (floating ? 12.0 : 0.0));

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final theme = GlassTheme.maybeOf(context);
    final topPad = MediaQuery.paddingOf(context).top;
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    final hasDrawer = Scaffold.maybeOf(context)?.hasDrawer ?? false;

    Widget? lead = leading;
    if (lead == null && automaticallyImplyLeading && canPop) {
      lead = GlassIconButton(
        size: GlassButtonSize.sm,
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => Navigator.of(context).maybePop(),
      );
    } else if (lead == null && automaticallyImplyLeading && hasDrawer) {
      lead = GlassIconButton(
        size: GlassButtonSize.sm,
        icon: const Icon(Icons.menu_rounded),
        onPressed: () => Scaffold.of(context).openDrawer(),
      );
    }

    final bar = GlassLayer(
      material: material,
      color: color,
      tint: tint,
      blur: blur,
      borderRadius: borderRadius ?? BorderRadius.circular(floating ? 28 : 0),
      swell: false,
      pull: false,
      isButton: false,
      optics: GlassPresets.pane.merge(theme?.defaultOptics).merge(optics),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: NavigationToolbar(
                leading: lead == null
                    ? null
                    : SizedBox(
                        width: leadingWidth,
                        child: Center(widthFactor: 1, child: lead),
                      ),
                middleSpacing: titleSpacing ?? NavigationToolbar.kMiddleSpacing,
                middle: title == null
                    ? null
                    : DefaultTextStyle.merge(
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: tokens.text,
                        ),
                        child: title!,
                      ),
                trailing: actions.isEmpty
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < actions.length; i++) ...[
                            if (i > 0) const SizedBox(width: 6),
                            actions[i],
                          ],
                        ],
                      ),
                centerMiddle: centerTitle,
              ),
            ),
          ),
          if (bottom != null) bottom!,
        ],
      ),
    );

    return Padding(
      padding: margin ??
          EdgeInsets.fromLTRB(
            floating ? 14 : 0,
            topPad + (floating ? 6 : 0),
            floating ? 14 : 0,
            0,
          ),
      child: bar,
    );
  }
}

/// Sliver variant of [GlassAppBar] with iOS large-title collapse behavior.
class GlassSliverAppBar extends StatelessWidget {
  const GlassSliverAppBar({
    required this.title,
    this.leading,
    this.actions = const [],
    this.expandedHeight = 112.0,
    this.pinned = true,
    this.tint = 0.72,
    this.blur = 10.0,
    super.key,
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;
  final double expandedHeight;
  final bool pinned;
  final double tint;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return SliverAppBar(
      pinned: pinned,
      expandedHeight: expandedHeight,
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: leading,
      actions: actions,
      flexibleSpace: GlassLayer(
        material: GlassMaterial.clear,
        tint: tint,
        blur: blur,
        borderRadius: BorderRadius.zero,
        swell: false,
        pull: false,
        isButton: false,
        optics: GlassPresets.pane,
        padding: EdgeInsets.zero,
        child: FlexibleSpaceBar(
          titlePadding: const EdgeInsetsDirectional.only(start: 20, bottom: 14),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: tokens.text,
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating iOS 26 Liquid Glass bottom navigation dock (`NavigationBar` /
/// `BottomNavigationBar` / `CupertinoTabBar` replacement) with an animated
/// sliding glass pill behind the active destination.
class GlassNavigationBar extends StatelessWidget {
  const GlassNavigationBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.height = 64.0,
    this.tint = 0.68,
    this.blur = 10.25,
    this.color,
    this.activeIndicatorColor,
    this.borderRadius,
    this.margin,
    this.optics,
    this.floating = true,
    super.key,
  });

  final List<GlassNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final double height;
  final double tint;
  final double blur;
  final Color? color;
  final Color? activeIndicatorColor;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? margin;
  final GlassOptics? optics;
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final theme = GlassTheme.maybeOf(context);
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final radius = borderRadius ?? BorderRadius.circular(floating ? 34 : 0);

    return Padding(
      padding: margin ??
          EdgeInsets.fromLTRB(
            floating ? 16 : 0,
            0,
            floating ? 16 : 0,
            floating ? math.max(12.0, bottomPad) : bottomPad,
          ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: const [
            BoxShadow(
              color: Color(0x18000000),
              blurRadius: 32,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: GlassLayer(
          material: GlassMaterial.clear,
          color: color,
          tint: tint,
          blur: blur,
          borderRadius: radius,
          swell: false,
          pull: false,
          isButton: false,
          optics: GlassPresets.pane.merge(theme?.defaultOptics).merge(optics),
          padding: const EdgeInsets.all(14),
          child: SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final count = math.max(1, destinations.length);
                  final itemW = constraints.maxWidth / count;
                  return Stack(
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 320),
                        curve: const Cubic(0.22, 1.0, 0.36, 1.0),
                        left: selectedIndex.clamp(0, count - 1) * itemW,
                        top: 0,
                        bottom: 0,
                        width: itemW,
                        child: Container(
                          decoration: BoxDecoration(
                            color: activeIndicatorColor ??
                                tokens.text.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < destinations.length; i++)
                            Expanded(
                              child: _NavBarItem(
                                destination: destinations[i],
                                selected: i == selectedIndex,
                                tokens: tokens,
                                onTap: () => onDestinationSelected(i),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.destination,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final GlassNavDestination destination;
  final bool selected;
  final GlassTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? tokens.accent : tokens.textMuted;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconTheme.merge(
                data: IconThemeData(size: 22, color: fg),
                child: selected
                    ? (destination.selectedIcon ?? destination.icon)
                    : destination.icon,
              ),
              if (destination.badge != null)
                Positioned(
                  right: -10,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.systemRed,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      destination.badge!,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            destination.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Vertical Liquid Glass side navigation rail for tablets & desktops.
class GlassNavigationRail extends StatelessWidget {
  const GlassNavigationRail({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.leading,
    this.trailing,
    this.extended = false,
    super.key,
  });

  final List<GlassNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget? leading;
  final Widget? trailing;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: GlassLayer(
        material: GlassMaterial.clear,
        tint: 0.72,
        blur: 10.25,
        borderRadius: BorderRadius.circular(28),
        swell: false,
        pull: false,
        isButton: false,
        optics: GlassPresets.pane,
        child: Container(
          width: extended ? 200 : 76,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
          child: Column(
            children: [
              if (leading != null) ...[leading!, const SizedBox(height: 16)],
              for (var i = 0; i < destinations.length; i++) ...[
                if (i > 0) const SizedBox(height: 6),
                InkWell(
                  onTap: () => onDestinationSelected(i),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: i == selectedIndex
                          ? tokens.accent.withValues(alpha: 0.14)
                          : Colors.transparent,
                    ),
                    child: Row(
                      mainAxisAlignment: extended
                          ? MainAxisAlignment.start
                          : MainAxisAlignment.center,
                      children: [
                        IconTheme.merge(
                          data: IconThemeData(
                            size: 22,
                            color: i == selectedIndex
                                ? tokens.accent
                                : tokens.textMuted,
                          ),
                          child: i == selectedIndex
                              ? (destinations[i].selectedIcon ??
                                  destinations[i].icon)
                              : destinations[i].icon,
                        ),
                        if (extended) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              destinations[i].label,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: i == selectedIndex
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: i == selectedIndex
                                    ? tokens.accent
                                    : tokens.text,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              const Spacer(),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

/// Frosted Liquid Glass navigation drawer (`Drawer` / `NavigationDrawer`).
class GlassNavigationDrawer extends StatelessWidget {
  const GlassNavigationDrawer({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.header,
    this.footer,
    super.key,
  });

  final List<GlassNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
        child: GlassLayer(
          material: GlassMaterial.clear,
          tint: 0.72,
          blur: 10.25,
          borderRadius: BorderRadius.circular(32),
          swell: false,
          pull: false,
          isButton: false,
          optics: GlassPresets.pane,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (header != null) ...[
                    header!,
                    const SizedBox(height: 14),
                  ],
                  Expanded(
                    child: ListView.separated(
                      itemCount: destinations.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 4),
                      itemBuilder: (context, i) {
                        final selected = i == selectedIndex;
                        final d = destinations[i];
                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          selected: selected,
                          selectedTileColor:
                              tokens.accent.withValues(alpha: 0.14),
                          leading: IconTheme.merge(
                            data: IconThemeData(
                              color: selected ? tokens.accent : tokens.text,
                            ),
                            child: selected ? (d.selectedIcon ?? d.icon) : d.icon,
                          ),
                          title: Text(
                            d.label,
                            style: TextStyle(
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w500,
                              color: selected ? tokens.accent : tokens.text,
                            ),
                          ),
                          trailing: d.badge == null
                              ? null
                              : Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.systemRed,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    d.badge!,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                          onTap: () => onDestinationSelected(i),
                        );
                      },
                    ),
                  ),
                  if (footer != null) footer!,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Liquid Glass breadcrumb trail (`Home / Library / Liquid Glass`).
class GlassBreadcrumbs extends StatelessWidget {
  const GlassBreadcrumbs({
    required this.items,
    this.onTap,
    super.key,
  });

  final List<String> items;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassLayer(
      material: GlassMaterial.clear,
      tint: 0.58,
      blur: 6.0,
      swell: false,
      pull: false,
      isButton: false,
      optics: GlassPresets.pane,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0)
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: tokens.textMuted,
                ),
              GestureDetector(
                onTap: onTap == null ? null : () => onTap!(i),
                child: Text(
                  items[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: i == items.length - 1
                        ? FontWeight.w600
                        : FontWeight.w500,
                    color: i == items.length - 1
                        ? tokens.text
                        : tokens.textMuted,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Liquid Glass pagination bar with active pill highlight.
class GlassPagination extends StatelessWidget {
  const GlassPagination({
    required this.pageCount,
    required this.currentPage,
    required this.onPageChanged,
    super.key,
  });

  final int pageCount;
  final int currentPage;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassLayer(
      material: GlassMaterial.clear,
      tint: 0.62,
      blur: 8.0,
      swell: false,
      pull: false,
      isButton: false,
      optics: GlassPresets.pane,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: currentPage > 1
                  ? () => onPageChanged(currentPage - 1)
                  : null,
              icon: const Icon(Icons.chevron_left_rounded, size: 18),
            ),
            for (var p = 1; p <= pageCount; p++)
              GestureDetector(
                onTap: () => onPageChanged(p),
                child: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p == currentPage
                        ? tokens.accent
                        : Colors.transparent,
                  ),
                  child: Text(
                    '$p',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: p == currentPage ? Colors.white : tokens.text,
                    ),
                  ),
                ),
              ),
            IconButton(
              onPressed: currentPage < pageCount
                  ? () => onPageChanged(currentPage + 1)
                  : null,
              icon: const Icon(Icons.chevron_right_rounded, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}

/// Circular Liquid Glass icon button with optional toggle selection.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    required this.icon,
    required this.onPressed,
    this.size = GlassButtonSize.md,
    this.selected = false,
    this.material = GlassMaterial.clear,
    this.color,
    this.tooltip,
    super.key,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final GlassButtonSize size;
  final bool selected;
  final GlassMaterial material;
  final Color? color;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final dim = switch (size) {
      GlassButtonSize.sm => 32.0,
      GlassButtonSize.md => 40.0,
      GlassButtonSize.lg => 48.0,
      GlassButtonSize.xl => 56.0,
    };
    final iconSz = switch (size) {
      GlassButtonSize.sm => 16.0,
      GlassButtonSize.md => 18.0,
      GlassButtonSize.lg => 20.0,
      GlassButtonSize.xl => 24.0,
    };
    final btn = GlassLayer(
      material: selected ? GlassMaterial.tinted : material,
      color: selected ? (color ?? tokens.accent) : color,
      borderRadius: BorderRadius.circular(dim * 0.5),
      cohesion: false,
      onTap: onPressed,
      child: SizedBox(
        width: dim,
        height: dim,
        child: Center(
          child: IconTheme.merge(
            data: IconThemeData(
              size: iconSz,
              color: selected ? Colors.white : tokens.text,
            ),
            child: icon,
          ),
        ),
      ),
    );
    return tooltip == null ? btn : Tooltip(message: tooltip!, child: btn);
  }
}

/// Liquid Glass Floating Action Button (`sm`, `md`, `lg`, and `extended`).
class GlassFloatingActionButton extends StatelessWidget {
  const GlassFloatingActionButton({
    required this.icon,
    required this.onPressed,
    this.label,
    this.color,
    this.material = GlassMaterial.tinted,
    this.mini = false,
    super.key,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String? label;
  final Color? color;
  final GlassMaterial material;
  final bool mini;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final fg = material == GlassMaterial.tinted ? Colors.white : tokens.text;
    final h = mini ? 42.0 : 56.0;

    return GlassLayer(
      material: material,
      color: color ?? (material == GlassMaterial.tinted ? tokens.accent : null),
      borderRadius: BorderRadius.circular(999),
      cohesion: false,
      onTap: onPressed,
      child: Container(
        height: h,
        constraints: BoxConstraints(minWidth: h),
        padding: EdgeInsets.symmetric(horizontal: label == null ? 0 : 20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconTheme.merge(
              data: IconThemeData(size: 22, color: fg),
              child: icon,
            ),
            if (label != null) ...[
              const SizedBox(width: 10),
              Text(
                label!,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Outlined glass button with a crisp Fresnel-tinted hairline border.
class GlassOutlinedButton extends StatelessWidget {
  const GlassOutlinedButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.size = GlassButtonSize.md,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final GlassButtonSize size;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassButton(
      label: label,
      icon: icon,
      size: size,
      tint: 0.15,
      optics: GlassOptics(
        borderColor: tokens.text,
        borderAlpha: 0.25,
        borderWidth: 1.2,
      ),
      onPressed: onPressed,
    );
  }
}

/// Split glass action pill: main button + trailing dropdown trigger.
class GlassSplitButton extends StatelessWidget {
  const GlassSplitButton({
    required this.label,
    required this.onPressed,
    required this.onMenuPressed,
    this.icon,
    this.material = GlassMaterial.clear,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final VoidCallback onMenuPressed;
  final Widget? icon;
  final GlassMaterial material;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final fg = material == GlassMaterial.tinted ? Colors.white : tokens.text;
    return GlassLayer(
      material: material,
      color: material == GlassMaterial.tinted ? tokens.accent : null,
      child: SizedBox(
        height: 40,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: onPressed,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(999),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 18, right: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      IconTheme.merge(
                        data: IconThemeData(size: 16, color: fg),
                        child: icon!,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: 1,
              height: 18,
              color: fg.withValues(alpha: 0.22),
            ),
            InkWell(
              onTap: onMenuPressed,
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(999),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Borderless text-style glass button that still swells and refracts on hover/press.
class GlassTextButton extends StatelessWidget {
  const GlassTextButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.color,
    this.size = GlassButtonSize.md,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final Color? color;
  final GlassButtonSize size;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassButton(
      label: label,
      icon: icon,
      iconPosition: GlassButtonIconPosition.start,
      size: size,
      tint: 0.08,
      blur: 0.0,
      foregroundColor: color ?? tokens.accent,
      optics: const GlassOptics(borderAlpha: 0.0, borderWidth: 0.0),
      onPressed: onPressed,
    );
  }
}

/// High-emphasis tinted Liquid Glass filled action button.
class GlassFilledButton extends StatelessWidget {
  const GlassFilledButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.color,
    this.size = GlassButtonSize.md,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final Color? color;
  final GlassButtonSize size;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return GlassButton(
      label: label,
      icon: icon,
      iconPosition: GlassButtonIconPosition.start,
      size: size,
      material: GlassMaterial.tinted,
      color: color ?? tokens.accent,
      foregroundColor: Colors.white,
      onPressed: onPressed,
    );
  }
}

/// Elevated frosted glass button with deeper specular bezel and ambient lift.
class GlassElevatedButton extends StatelessWidget {
  const GlassElevatedButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.size = GlassButtonSize.md,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final GlassButtonSize size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: GlassButton(
        label: label,
        icon: icon,
        iconPosition: GlassButtonIconPosition.start,
        size: size,
        material: GlassMaterial.clear,
        tint: 0.78,
        blur: 10.0,
        onPressed: onPressed,
      ),
    );
  }
}

/// Scrollable or fixed [PreferredSizeWidget] Liquid Glass tab bar for
/// [GlassAppBar.bottom] or standalone top tab strips.
class GlassTabBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassTabBar({
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.scrollable = false,
    super.key,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final bool scrollable;

  @override
  Size get preferredSize => const Size.fromHeight(44);

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final items = [
      for (var i = 0; i < tabs.length; i++)
        GestureDetector(
          onTap: () => onChanged(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: i == selectedIndex
                  ? tokens.accent.withValues(alpha: 0.16)
                  : Colors.transparent,
            ),
            child: Text(
              tabs[i],
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: i == selectedIndex
                    ? FontWeight.w700
                    : FontWeight.w500,
                color: i == selectedIndex ? tokens.accent : tokens.textMuted,
              ),
            ),
          ),
        ),
    ];

    return GlassLayer(
      material: GlassMaterial.clear,
      tint: 0.6,
      blur: 8.0,
      swell: false,
      pull: false,
      isButton: false,
      optics: GlassPresets.pane,
      child: SizedBox(
        height: 44,
        child: scrollable
            ? ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                itemBuilder: (_, i) => items[i],
                separatorBuilder: (context, index) => const SizedBox(width: 4),
                itemCount: items.length,
              )
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: items,
                ),
              ),
      ),
    );
  }
}

/// Floating Liquid Glass Bottom App Bar with optional inline actions + FAB slot.
class GlassBottomAppBar extends StatelessWidget {
  const GlassBottomAppBar({
    required this.actions,
    this.trailingAction,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    super.key,
  });

  final List<Widget> actions;
  final Widget? trailingAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: padding,
        child: GlassLayer(
          material: GlassMaterial.clear,
          tint: 0.72,
          blur: 14.0,
          swell: false,
          pull: false,
          isButton: false,
          optics: GlassPresets.pane,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                ...actions,
                const Spacer(),
                if (trailingAction != null) trailingAction!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pull-to-refresh wrapper styled with Liquid Glass accent & surface tokens.
class GlassRefreshIndicator extends StatelessWidget {
  const GlassRefreshIndicator({
    required this.onRefresh,
    required this.child,
    this.color,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return RefreshIndicator.adaptive(
      onRefresh: onRefresh,
      color: color ?? tokens.accent,
      backgroundColor: tokens.surface.withValues(alpha: 0.92),
      child: child,
    );
  }
}
