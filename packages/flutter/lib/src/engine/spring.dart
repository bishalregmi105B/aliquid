import 'dart:math' as math;

/// Speed and damping parameters for a damped harmonic spring.
class SpringConfig {
  const SpringConfig(this.omega, this.zeta);

  /// Natural angular frequency in rad/s.
  final double omega;

  /// Damping ratio (`< 1` bounces, `1` is critically damped).
  final double zeta;

  /// Converts mass, stiffness, and damping into `(omega, zeta)`.
  factory SpringConfig.fromMass({
    required double mass,
    required double stiffness,
    required double damping,
  }) {
    final m = math.max(0.05, mass);
    final k = math.max(1.0, stiffness);
    final omega = math.sqrt(k / m);
    final zeta = math.max(0.05, damping / (2.0 * math.sqrt(k * m)));
    return SpringConfig(omega, zeta);
  }
}

/// Mutable state of a single 1D damped spring.
class GlassSpring {
  GlassSpring([this.x = 0.0, this.v = 0.0]);

  double x;
  double v;

  void reset([double value = 0.0]) {
    x = value;
    v = 0.0;
  }
}

/// Advances [s] toward [target] over [dt] seconds using an analytical damped
/// harmonic oscillator. Returns `true` while the spring is still moving.
bool stepSpring(
  GlassSpring s,
  double target,
  SpringConfig config,
  double dt,
) {
  final omega = config.omega;
  final zeta = config.zeta;
  final d = s.x - target;

  if (zeta > 0.9995) {
    final b = s.v + omega * d;
    final e = math.exp(-omega * dt);
    s.x = target + (d + b * dt) * e;
    s.v = (s.v - omega * b * dt) * e;
  } else {
    final wd = omega * math.sqrt(1.0 - zeta * zeta);
    final b = (s.v + zeta * omega * d) / wd;
    final e = math.exp(-zeta * omega * dt);
    final cosVal = math.cos(wd * dt);
    final sinVal = math.sin(wd * dt);
    final x = (d * cosVal + b * sinVal) * e;
    s.x = target + x;
    s.v = e * wd * (b * cosVal - d * sinVal) - zeta * omega * x;
  }

  final scale = math.max(1.0, target.abs());
  final settled =
      (s.x - target).abs() < 5e-4 * scale && s.v.abs() < 0.005 * scale;
  if (settled) {
    s.x = target;
    s.v = 0.0;
  }
  return !settled;
}

/// Rubber-band resistance curve: follows 1:1 near zero, asymptotically
/// approaches [limit] without ever reaching it.
double rubberBand(double offset, double limit, [double resistance = 0.55]) {
  if (limit <= 0) return 0.0;
  final sign = offset < 0 ? -1.0 : (offset > 0 ? 1.0 : 0.0);
  return sign *
      limit *
      (1.0 - 1.0 / ((offset.abs() * resistance) / limit + 1.0));
}

/// GLSL-style Hermite interpolation clamped to `[0, 1]`.
double smoothStep(double edge0, double edge1, double x) {
  if (edge1 == edge0) return x >= edge1 ? 1.0 : 0.0;
  final t = ((x - edge0) / (edge1 - edge0)).clamp(0.0, 1.0);
  return t * t * (3.0 - 2.0 * t);
}

/// Linear interpolation.
double lerpDoubleVal(double a, double b, double t) => a + (b - a) * t;

/// Motion tempo matching `GlassTempo` from `bilalgursen/liquid-glass`.
enum GlassTempo {
  /// Original tuned timing.
  standard,

  /// Emil Kowalski's crisp UI motion timings (~250ms open, ~200ms close).
  quick,
}

/// Global tempo controller for Liquid Glass animations.
class GlassTempoController {
  GlassTempoController._();

  static GlassTempo current = GlassTempo.standard;
}

/// All named spring configurations used across the Liquid Glass kit.
abstract final class GlassSprings {
  static const press = SpringConfig(16.0, 0.6);
  static const hoverX = SpringConfig(17.0, 0.42);
  static const hoverY = SpringConfig(12.0, 0.34);
  static const dropletOut = SpringConfig(5.0, 0.72);
  static const dropletIn = SpringConfig(13.0, 0.7);
  static const budBody = SpringConfig(9.0, 0.6);
  static const budOut = SpringConfig(10.8, 0.75);
  static const budIn = SpringConfig(31.46, 1.0);
  static const slide = SpringConfig(14.0, 0.75);
  static const drag = SpringConfig(40.0, 0.999);
}

/// Press glow constants (`GLOW` / `GLOW_SMALL` / `GLOW_BRIEF` in `engine.ts`).
abstract final class GlassGlowConstants {
  static const double amount = 3.55;
  static const double stack = 3.0;
  static const double select = 0.45;
  static const double selectReach = 1.6;
  static const double selectSpread = 1.2;
  static const double selectLeave = 0.5;
  static const double reach = 1.65;
  static const double spread = 3.0;
  static const double hold = 0.2;
  static const double riseSpeed = 60.0;
  static const double fadeSpeed = 5.5;
  static const double spreadSpeed = 5.0;
  static const double cover = 0.9;
  static const double coverUntil = 0.1;
  static const double coverFadeSpeed = 10.0;
  static const double halo = 0.35;

  // Small control overrides
  static const double smallReach = 0.7;
  static const double smallSpread = 0.7;
  static const double smallRiseSpeed = 24.0;
  static const double smallCoverUntil = 0.5;

  // Brief landing flash overrides
  static const double briefHold = 0.05;
  static const double briefRiseSpeed = 90.0;
  static const double briefFadeSpeed = 11.0;
  static const double briefSpreadSpeed = 10.0;
}

/// Pointer light constants (`LIGHT` in `engine.ts`).
abstract final class GlassLightConstants {
  static const bool enabled = true;
  static const double strength = 0.3;
  static const double strengthDark = 0.16;
  static const double press = 1.0;
  static const double size = 0.9;
  static const double sizeMin = 36.0;
  static const double sizeMax = 180.0;
  static const double rise = 0.24;
  static const double riseBounce = 0.2;
  static const double fade = 0.42;
}

/// Rubber-band drag pull constants (`PULL` in `engine.ts`).
abstract final class GlassPullConstants {
  static const bool enabled = true;
  static const double smallUntil = 72.0;
  static const double smallReach = 4.0;
  static const double smallReachPerPx = 0.15;
  static const double reach = 3.0;
  static const double reachPerPx = 0.04;
  static const double reachMax = 10.0;
  static const double resistance = 0.55;
  static const double follow = 0.18;
  static const double followPerPx = 5e-4;
  static const double release = 0.5;
  static const double releaseBounce = 0.42;
  static const double stretch = 0.5;
  static const double stretchPerSpeed = 7e-5;
  static const double stretchPerDrift = 5e-5;
  static const double smallStretchMax = 0.2;
  static const double stretchMax = 0.12;
}

/// Button cohesion constants (`COHESION` in `engine.ts`).
abstract final class GlassCohesionConstants {
  static const bool enabled = true;
  static const double reach = 1.2;
  static const double reachMin = 2.0;
  static const double reachMax = 6.0;
  static const double light = 0.07;
  static const double lightFade = 1.0;

  static double softness(double height) {
    if (!enabled) return 0.0;
    return (reach * height).clamp(reachMin, math.max(reachMin, reachMax));
  }
}

/// Chain-budding droplet constants (`BUD` in `engine.ts`).
abstract final class GlassBudConstants {
  static const double wait = 0.117;
  static const double lead = 0.05;
  static const double stagger = 0.02;
  static const double from = 0.5;
  static const double seed = 0.35;
  static const double grown = 0.55;
  static const double grownStep = 0.05;
  static const double overshoot = 0.06;
  static const double softness = 0.26;
}

/// Gooey popup constants (`GOOEY` in `engine.ts`).
abstract final class GlassGooeyConstants {
  static const double weight = 6.0;
  static const double openSpeed = 11.0;
  static const double openDamping = 1.0;
  static const double closeSpeed = 26.0;
  static const double detachAt = 0.1;
  static const double snapSpeed = 5.6;
  static const double neckSoftness = 50.0;
  static const double neckPull = 11.0;
  static const double kick = 6.0;
  static const double recoilSpeed = 4.0;
  static const double recoilDamping = 1.0;
  static const double triggerSag = 6.0;
  static const double itemsAt = 0.85;
  static const double itemsGap = 0.06;
  static const double itemsFade = 0.22;
}

/// Morphing popup constants (`MORPH` in `engine.ts`).
abstract final class GlassMorphConstants {
  static const double openSpeed = 30.0;
  static const double openDamping = 1.0;
  static const double crossSpeed = 16.0;
  static const double crossDamping = 0.58;
  static const double calmSpeed = 12.0;
  static const double closePace = 1.7;
  static const double labelOut = 0.02;
  static const double contentFade = 0.75;
  static const double contentBlur = 5.5;
  static const double cornersFrom = 0.3;
  static const double weight = 8.0;
  static const double kick = 8.0;
  static const double swingSpeed = 17.5;
  static const double swingDamping = 0.6;
  static const double throwPx = 80.0;
  static const double openDelay = 0.1;
  static const double drop = 60.0;
  static const double dropDelay = 0.2;
  static const double dropSpeed = 9.0;
  static const double closeSpeed = 14.0;
  static const double closeFade = 0.12;
  static const double frostTo = 0.05;
}

/// Growing menu constants (`MENU` in `engine.ts`).
abstract final class GlassMenuConstants {
  static const double open = 0.94;
  static const double openBounce = 0.18;
  static const double close = 0.56;
  static const double closeBounce = 0.1;
  static const double lead = 1.6;
  static const double follow = 1.4;
  static const double round = 0.34;
  static const double roundFrom = 0.35;
  static const double roundUntil = 0.8;
  static const double labelFrom = 0.02;
  static const double labelTo = 0.3;
  static const double labelBlur = 3.0;
  static const double contentFrom = 0.4;
  static const double contentTo = 0.9;
  static const double closeFade = 0.12;
  static const double contentBlur = 6.0;
  static const double frostFrom = 0.0;
  static const double frostTo = 0.3;
}

/// Quick-tempo multipliers (`QUICK` in `engine.ts`).
abstract final class GlassQuickConstants {
  static const double stretchOpen = 2.12;
  static const double stretchClose = 1.12;
  static const double morphOpen = 3.4;
  static const double morphClose = 2.08;
  static const double menuOpen = 0.4;
  static const double menuClose = 0.27;
}
