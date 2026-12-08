import 'package:flutter/material.dart';

/// Surface material mode for a Liquid Glass element.
enum GlassMaterial {
  /// Transparent glass that refracts, disperses, and frosts what sits behind it.
  clear,

  /// Solid tinted glass shaded with bevel lighting, rim highlights, and drop shadow.
  tinted,
}

/// Gooey droplet separation state (used by `GlassActionButton`, `GlassInput`, `GlassSearch`).
enum GlassDropletMode {
  none,
  apart,
  merged,
}

/// Rim bending optics mode.
enum GlassBendMode {
  /// Bends along the bevel depth around the rim (default for buttons/controls).
  edge,

  /// Pulls radially toward the lens center near the rim (used by cards, dialogs, sheets).
  radial,

  /// Rounded bezel optics with optional center zoom & edge shine (Glisse-style).
  bezel,
}

/// Theme tokens matching `controls/glass/tokens.ts` and iOS 26 system colors.
@immutable
class GlassTokens {
  const GlassTokens({
    required this.surface,
    required this.track,
    required this.accent,
    required this.accentDeep,
    required this.frostCenter,
    required this.frostEdge,
    required this.text,
    required this.textMuted,
    required this.well,
    required this.systemBlue,
    required this.systemRed,
  });

  final Color surface;
  final Color track;
  final Color accent;
  final Color accentDeep;
  final Color frostCenter;
  final Color frostEdge;
  final Color text;
  final Color textMuted;
  final Color well;
  final Color systemBlue;
  final Color systemRed;

  static const light = GlassTokens(
    surface: Color(0xFFDEDFE2),
    track: Color(0xFFC6C5C9),
    accent: Color(0xFF3291FF),
    accentDeep: Color(0xFF02458F),
    frostCenter: Color(0xFFF9FAFC),
    frostEdge: Color(0xFFE2E4E9),
    text: Color(0xFF1D1D1F),
    textMuted: Color(0xFF6E6E75),
    well: Color(0x0E000000),
    systemBlue: Color(0xFF0088FF),
    systemRed: Color(0xFFFF383C),
  );

  static const dark = GlassTokens(
    surface: Color(0xFF17181C),
    track: Color(0xFF34353B),
    accent: Color(0xFF3291FF),
    accentDeep: Color(0xFF02458F),
    frostCenter: Color(0xFF2A2C31),
    frostEdge: Color(0xFF1C1D21),
    text: Color(0xFFF5F5F7),
    textMuted: Color(0xFF8D8D95),
    well: Color(0x0FFFFFFF),
    systemBlue: Color(0xFF0091FF),
    systemRed: Color(0xFFFF4245),
  );

  GlassTokens copyWith({
    Color? surface,
    Color? track,
    Color? accent,
    Color? accentDeep,
    Color? frostCenter,
    Color? frostEdge,
    Color? text,
    Color? textMuted,
    Color? well,
    Color? systemBlue,
    Color? systemRed,
  }) {
    return GlassTokens(
      surface: surface ?? this.surface,
      track: track ?? this.track,
      accent: accent ?? this.accent,
      accentDeep: accentDeep ?? this.accentDeep,
      frostCenter: frostCenter ?? this.frostCenter,
      frostEdge: frostEdge ?? this.frostEdge,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      well: well ?? this.well,
      systemBlue: systemBlue ?? this.systemBlue,
      systemRed: systemRed ?? this.systemRed,
    );
  }

  static GlassTokens of(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final theme = GlassTheme.maybeOf(context);
    if (theme != null) {
      final themed = brightness == Brightness.dark
          ? (theme.darkTokens ?? theme.tokens)
          : (theme.lightTokens ?? theme.tokens);
      if (themed != null) return themed;
    }
    return brightness == Brightness.dark ? dark : light;
  }
}

/// Global customization configuration for all `aliquid` widgets (by Ashlya).
@immutable
class GlassThemeData {
  const GlassThemeData({
    this.tokens,
    this.lightTokens,
    this.darkTokens,
    this.defaultOptics,
    this.defaultMaterial,
    this.defaultBlur,
    this.defaultTint,
    this.defaultBorderRadius,
    this.elevationShadow = true,
  });

  final GlassTokens? tokens;
  final GlassTokens? lightTokens;
  final GlassTokens? darkTokens;
  final GlassOptics? defaultOptics;
  final GlassMaterial? defaultMaterial;
  final double? defaultBlur;
  final double? defaultTint;
  final BorderRadius? defaultBorderRadius;
  final bool elevationShadow;

  GlassThemeData copyWith({
    GlassTokens? tokens,
    GlassTokens? lightTokens,
    GlassTokens? darkTokens,
    GlassOptics? defaultOptics,
    GlassMaterial? defaultMaterial,
    double? defaultBlur,
    double? defaultTint,
    BorderRadius? defaultBorderRadius,
    bool? elevationShadow,
  }) {
    return GlassThemeData(
      tokens: tokens ?? this.tokens,
      lightTokens: lightTokens ?? this.lightTokens,
      darkTokens: darkTokens ?? this.darkTokens,
      defaultOptics: defaultOptics ?? this.defaultOptics,
      defaultMaterial: defaultMaterial ?? this.defaultMaterial,
      defaultBlur: defaultBlur ?? this.defaultBlur,
      defaultTint: defaultTint ?? this.defaultTint,
      defaultBorderRadius: defaultBorderRadius ?? this.defaultBorderRadius,
      elevationShadow: elevationShadow ?? this.elevationShadow,
    );
  }
}

/// Inherited theme wrapper allowing app-wide or subtree customization of
/// [GlassTokens], [GlassOptics], blur, tint, material, and corner radii.
class GlassTheme extends InheritedWidget {
  const GlassTheme({
    required this.data,
    required super.child,
    super.key,
  });

  final GlassThemeData data;

  static GlassThemeData? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<GlassTheme>()?.data;
  }

  static GlassThemeData of(BuildContext context) {
    return maybeOf(context) ?? const GlassThemeData();
  }

  @override
  bool updateShouldNotify(covariant GlassTheme oldWidget) =>
      data != oldWidget.data;
}

/// Dark-mode specific overrides inside [GlassOptics].
@immutable
class GlassDarkOptics {
  const GlassDarkOptics({
    this.tint,
    this.tintColor,
    this.borderColor,
    this.borderAlpha,
    this.outlineColor,
    this.outlineAlpha,
  });

  final double? tint;
  final Color? tintColor;
  final Color? borderColor;
  final double? borderAlpha;
  final Color? outlineColor;
  final double? outlineAlpha;

  GlassDarkOptics copyWith({
    double? tint,
    Color? tintColor,
    Color? borderColor,
    double? borderAlpha,
    Color? outlineColor,
    double? outlineAlpha,
  }) {
    return GlassDarkOptics(
      tint: tint ?? this.tint,
      tintColor: tintColor ?? this.tintColor,
      borderColor: borderColor ?? this.borderColor,
      borderAlpha: borderAlpha ?? this.borderAlpha,
      outlineColor: outlineColor ?? this.outlineColor,
      outlineAlpha: outlineAlpha ?? this.outlineAlpha,
    );
  }
}

/// Fine-tuning of the Liquid Glass optical model.
/// Matches `GlassOptics` from `bilalgursen/liquid-glass/src/components/liquid-glass/glass-layer.tsx`.
@immutable
class GlassOptics {
  const GlassOptics({
    this.tintColor,
    this.borderColor,
    this.borderAlpha,
    this.borderWidth,
    this.outlineColor,
    this.outlineAlpha,
    this.outlineWidth,
    this.frostMix,
    this.frostEdge,
    this.saturation,
    this.refraction,
    this.bendMode,
    this.bendDepth,
    this.bendCurve,
    this.dispersion,
    this.magnify,
    this.zoom,
    this.rimShine,
    this.light,
    this.rim,
    this.rimWidth,
    this.bevel,
    this.fresnel,
    this.inner,
    this.reflection,
    this.caustic,
    this.cursorLight,
    this.shadow,
    this.shadowSoftness,
    this.shadowOffset,
    this.shadowFlush,
    this.dark,
  });

  final Color? tintColor;
  final Color? borderColor;
  final double? borderAlpha;
  final double? borderWidth;
  final Color? outlineColor;
  final double? outlineAlpha;
  final double? outlineWidth;
  final double? frostMix;
  final double? frostEdge;
  final double? saturation;
  final double? refraction;
  final GlassBendMode? bendMode;
  final double? bendDepth;
  final double? bendCurve;
  final double? dispersion;
  final double? magnify;
  final double? zoom;
  final double? rimShine;
  final double? light;
  final double? rim;
  final double? rimWidth;
  final double? bevel;
  final double? fresnel;
  final double? inner;
  final double? reflection;
  final double? caustic;
  final bool? cursorLight;
  final double? shadow;
  final double? shadowSoftness;
  final double? shadowOffset;
  final bool? shadowFlush;
  final GlassDarkOptics? dark;

  GlassOptics merge(GlassOptics? other) {
    if (other == null) return this;
    return GlassOptics(
      tintColor: other.tintColor ?? tintColor,
      borderColor: other.borderColor ?? borderColor,
      borderAlpha: other.borderAlpha ?? borderAlpha,
      borderWidth: other.borderWidth ?? borderWidth,
      outlineColor: other.outlineColor ?? outlineColor,
      outlineAlpha: other.outlineAlpha ?? outlineAlpha,
      outlineWidth: other.outlineWidth ?? outlineWidth,
      frostMix: other.frostMix ?? frostMix,
      frostEdge: other.frostEdge ?? frostEdge,
      saturation: other.saturation ?? saturation,
      refraction: other.refraction ?? refraction,
      bendMode: other.bendMode ?? bendMode,
      bendDepth: other.bendDepth ?? bendDepth,
      bendCurve: other.bendCurve ?? bendCurve,
      dispersion: other.dispersion ?? dispersion,
      magnify: other.magnify ?? magnify,
      zoom: other.zoom ?? zoom,
      rimShine: other.rimShine ?? rimShine,
      light: other.light ?? light,
      rim: other.rim ?? rim,
      rimWidth: other.rimWidth ?? rimWidth,
      bevel: other.bevel ?? bevel,
      fresnel: other.fresnel ?? fresnel,
      inner: other.inner ?? inner,
      reflection: other.reflection ?? reflection,
      caustic: other.caustic ?? caustic,
      cursorLight: other.cursorLight ?? cursorLight,
      shadow: other.shadow ?? shadow,
      shadowSoftness: other.shadowSoftness ?? shadowSoftness,
      shadowOffset: other.shadowOffset ?? shadowOffset,
      shadowFlush: other.shadowFlush ?? shadowFlush,
      dark: other.dark ?? dark,
    );
  }
}

/// Calibrated component presets matching the React kit's exact values.
abstract final class GlassPresets {
  /// Standard `GlassButton` / `GlassLayer` preset (`DESIGN_HEIGHT = 120`).
  static const button = GlassOptics(
    bendMode: GlassBendMode.edge,
    refraction: 1.0,
    bendDepth: 1.0,
    bendCurve: 1.6,
    dispersion: 0.12,
    magnify: 0.0,
    saturation: 1.0,
    rim: 1.0,
    rimWidth: 1.0,
    fresnel: 1.0,
    inner: 1.0,
    reflection: 1.0,
    caustic: 1.0,
    light: 1.0,
    cursorLight: true,
    shadow: 1.0,
    shadowSoftness: 1.0,
    shadowOffset: 1.0,
  );

  /// `GlassCard` preset: radial rim pull, 1.5x saturation, crisp dark/light borders.
  static const card = GlassOptics(
    bendMode: GlassBendMode.radial,
    borderColor: Color(0xFF000000),
    borderAlpha: 0.0,
    borderWidth: 0.95,
    outlineColor: Color(0xFF000000),
    outlineAlpha: 0.0,
    outlineWidth: 0.1,
    frostMix: 1.0,
    frostEdge: 1.0,
    saturation: 1.5,
    refraction: 1.0,
    bendDepth: 0.7,
    bendCurve: 12.0,
    dispersion: 0.0,
    magnify: 0.0,
    light: 0.0,
    cursorLight: false,
    shadow: 0.0,
    dark: GlassDarkOptics(
      tintColor: Color(0xFF282828),
      tint: 0.62,
      borderColor: Color(0xFFFFFFFF),
      borderAlpha: 0.45,
      outlineColor: Color(0xFF000000),
      outlineAlpha: 0.17,
    ),
  );

  /// Overlay pane preset (`GlassDialog`, `GlassPopup`, `GlassAccordion`, `GlassToast`).
  static const pane = GlassOptics(
    bendMode: GlassBendMode.radial,
    borderColor: Color(0xFF000000),
    borderAlpha: 0.08,
    borderWidth: 0.3,
    frostMix: 0.89,
    frostEdge: 1.15,
    saturation: 1.5,
    refraction: 1.0,
    bendDepth: 0.7,
    bendCurve: 12.0,
    dispersion: 0.0,
    magnify: 0.0,
    light: 0.0,
    cursorLight: false,
    shadow: 0.0,
    dark: GlassDarkOptics(
      tintColor: Color(0xFF000000),
      tint: 0.6,
      borderColor: Color(0xFFFFFFFF),
      borderAlpha: 0.79,
    ),
  );

  /// `GlassInput` & `GlassSearch` preset: frosted field with vivid 2x saturation & hairline outline.
  static const field = GlassOptics(
    outlineColor: Color(0xFF000000),
    outlineAlpha: 0.13,
    outlineWidth: 0.85,
    inner: 0.25,
    reflection: 0.25,
    caustic: 0.25,
    rim: 0.75,
    saturation: 2.0,
    shadow: 1.74,
    shadowSoftness: 4.17,
    shadowOffset: 1.82,
    shadowFlush: true,
  );
}

/// Complete per-frame specification sent to the Liquid Glass shader/painter.
@immutable
class GlassLensFrame {
  const GlassLensFrame({
    required this.center,
    required this.halfSize,
    required this.unit,
    required this.corners,
    required this.bevel,
    this.band = 0.0,
    this.stretchX = 1.0,
    this.stretchY = 1.0,
    this.bodyX = 0.0,
    this.shiftX = 0.0,
    this.dropletX = 0.0,
    this.dropletR = 0.0,
    this.dropletK = 0.0,
    this.chainDroplets = const [],
    this.blobRect,
    this.blobRadius = 0.0,
    this.blobK = 0.0,
    this.blobNeckX = 0.0,
    this.blobNeckW = 0.0,
    this.blobOwnMaterial = false,
    this.blobFrostCover = 0.0,
    this.blobFrostBlur = 0.0,
    this.blobBendCurve = 12.0,
    this.blobEdgeBand = 0.35,
    this.blobColor = const Color(0xFFFFFFFF),
    this.refract = 37.0,
    this.mag = 0.0,
    this.disp = 0.12,
    this.frost = 0.0,
    this.frostBlur = 0.0,
    this.frostMix = 1.0,
    this.frostEdge = 1.0,
    this.saturation = 1.0,
    this.bendCurve = 1.6,
    this.edgeBand = 0.35,
    this.radial = 0.0,
    this.bezelDepth = 0.0,
    this.bezelBend = 0.0,
    this.bezelZoom = 1.0,
    this.bezelSplit = 0.0,
    this.bezelShine = 0.0,
    this.rim = 0.55,
    this.rimWidth = 1.0,
    this.fresnel = 1.0,
    this.inner = 0.1,
    this.topRefl = 0.3,
    this.topBase = 0.02,
    this.caustic = 0.08,
    this.strength = 1.0,
    this.lightDir = const Offset(0.6, -0.8),
    this.lightMix = 0.0,
    this.textured = true,
    this.color = const Color(0xFFFFFFFF),
    this.edgeClear = 0.0,
    this.surface = const Color(0xFFDEDFE2),
    this.shadowAmount = 0.12,
    this.shadowSoft = 34.0,
    this.shadowOffset = 22.0,
    this.shadowFlush = false,
    this.border = const Color(0xFFFFFFFF),
    this.borderAlpha = 0.0,
    this.borderWidth = 1.0,
    this.outline = const Color(0xFF000000),
    this.outlineAlpha = 0.0,
    this.outlineWidth = 1.0,
    this.glowCenter = Offset.zero,
    this.glowRadius = 1.0,
    this.glowAmount = 0.0,
    this.glowBlob = 1.0,
    this.glowHaloAmount = 0.0,
    this.glowHaloOnBlob = false,
    this.pointerLightCenter = Offset.zero,
    this.pointerLightRadius = 1.0,
    this.pointerLightStrength = 0.0,
    this.frostCenter = const Color(0xFFF9FAFC),
    this.frostEdgeColor = const Color(0xFFE2E4E9),
    this.useFrostGradient = false,
    this.nearCenter = Offset.zero,
    this.nearHalfSize = Size.zero,
    this.nearRadius = 0.0,
    this.nearK = 0.0,
    this.hasNear = false,
  });

  /// Lens center in local logical coordinates of the widget.
  final Offset center;

  /// Half size `(hx, hy)` in design units.
  final Size halfSize;

  /// Logical px per design unit.
  final double unit;

  /// Four corner radii `(TL, TR, BR, BL)` in design units.
  final List<double> corners;

  final double bevel;
  final double band;
  final double stretchX;
  final double stretchY;
  final double bodyX;
  final double shiftX;

  final double dropletX;
  final double dropletR;
  final double dropletK;
  final List<({double x, double r})> chainDroplets;

  final Rect? blobRect;
  final double blobRadius;
  final double blobK;
  final double blobNeckX;
  final double blobNeckW;
  final bool blobOwnMaterial;
  final double blobFrostCover;
  final double blobFrostBlur;
  final double blobBendCurve;
  final double blobEdgeBand;
  final Color blobColor;

  final double refract;
  final double mag;
  final double disp;
  final double frost;
  final double frostBlur;
  final double frostMix;
  final double frostEdge;
  final double saturation;
  final double bendCurve;
  final double edgeBand;
  final double radial;
  final double bezelDepth;
  final double bezelBend;
  final double bezelZoom;
  final double bezelSplit;
  final double bezelShine;

  final double rim;
  final double rimWidth;
  final double fresnel;
  final double inner;
  final double topRefl;
  final double topBase;
  final double caustic;
  final double strength;
  final Offset lightDir;
  final double lightMix;
  final bool textured;

  final Color color;
  final double edgeClear;
  final Color surface;
  final double shadowAmount;
  final double shadowSoft;
  final double shadowOffset;
  final bool shadowFlush;

  final Color border;
  final double borderAlpha;
  final double borderWidth;
  final Color outline;
  final double outlineAlpha;
  final double outlineWidth;

  final Offset glowCenter;
  final double glowRadius;
  final double glowAmount;
  final double glowBlob;
  final double glowHaloAmount;
  final bool glowHaloOnBlob;

  final Offset pointerLightCenter;
  final double pointerLightRadius;
  final double pointerLightStrength;

  final Color frostCenter;
  final Color frostEdgeColor;
  final bool useFrostGradient;

  final Offset nearCenter;
  final Size nearHalfSize;
  final double nearRadius;
  final double nearK;
  final bool hasNear;
}
