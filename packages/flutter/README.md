# aliquid (by Ashlya)

> Developed by **Ashlya**

Full iOS 26 **Liquid Glass UI** design system, real-time Impeller GPU shader engine, and complete web & mobile UI component kit for **Flutter** (Android, iOS, macOS, Windows, Linux, Web) — built on [`bilalgursen/liquid-glass`](https://liquidglass.onemorethink.dev/docs) with full Material/Cupertino flexibility.

---

## Highlights
- **Real-Time Impeller Refraction (`ImageFilter.shader`)**: Live backdrop bending, RGB chromatic dispersion, bevel height-field normals, Fresnel rim lighting, warm caustics, inner shading, golden-angle frosted blur, pointer touch glow (`GLOW`), pointer light (`LIGHT`), gooey droplets (`apart`/`merged`), chain-budding droplets (`BUD`), and neighbor cohesion (`COHESION`).
- **Automatic Nesting & Skia/Web Safety**: Automatically detects nested glass surfaces (`_GlassNestingScope`) and non-Impeller renderers (`_FallbackGlassSurface`) so inner buttons, chips, and inputs inside `GlassAppBar` or `GlassCard` never suffer coordinate shifts.
- **Max-Tier Global Customization (`GlassTheme` & `GlassOptics`)**: Override accent, surface, light/dark tokens, default blur, tint, corner radii, shadow visibility, and optics globally via `GlassTheme` or per widget via `GlassOptics`.
- **Full Material `Scaffold` Parity**: `GlassScaffold` exposes all standard `Scaffold` APIs (`drawer`, `endDrawer`, `persistentFooterButtons`, `bottomSheet`, `resizeToAvoidBottomInset`, `floatingActionButtonAnimator`, etc.) plus floating glass chrome and `background` layers.

---

## Installation

```yaml
dependencies:
  aliquid: ^1.0.0
```

Preload shaders before `runApp`:

```dart
import 'package:aliquid/aliquid.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GlassShaders.ensureLoaded();
  runApp(const MyApp());
}
```

---

## Global Theming & Max Customization

```dart
GlassTheme(
  data: GlassThemeData(
    lightTokens: GlassTokens.light.copyWith(accent: const Color(0xFF0088FF)),
    darkTokens: GlassTokens.dark.copyWith(accent: const Color(0xFF60A5FA)),
    defaultBlur: 8.0,
    defaultTint: 0.70,
    defaultBorderRadius: BorderRadius.circular(24),
    defaultOptics: const GlassOptics(
      dispersion: 0.16,
      saturation: 1.35,
      fresnel: 1.1,
    ),
  ),
  child: GlassScaffold(
    background: MyGradientWallpaper(),
    appBar: const GlassAppBar(title: Text('Liquid Glass')),
    bottomNavigationBar: GlassNavigationBar(...),
    floatingActionButton: GlassFloatingActionButton(...),
    body: ...,
  ),
)
```

---

## Complete Component Catalog

### Engine & Optical Primitives
* `GlassLayer`, `GlassLensSurface`, `GlassReveal`, `GlassSwap`
* `GlassTheme`, `GlassThemeData`, `GlassTokens`, `GlassOptics`, `GlassDarkOptics`, `GlassPresets`, `GlassMaterial`, `GlassBendMode`, `GlassDropletMode`
* `GlassCohesionScope`, `GlassCohesionController`, `GlassGatherScope`, `GlassSweepFrom`
* `GlassSpring`, `GlassSprings`, `GlassTempo`, `stepSpring`, `rubberBand`

### Core 21 Refracting Kit
* `GlassButton`, `GlassActionButton`, `GlassButtonGroup`, `GlassTabs`, `GlassBadge`, `GlassSlideToConfirm`, `GlassCard`
* `GlassRangeSlider`, `GlassSwitch`, `GlassCheckbox`, `GlassRadioGroup`
* `GlassSelect`, `GlassDropdownMenu`, `GlassPopover`, `GlassMenu`, `GlassPopupAnchor`, `GlassPopupController`
* `GlassSearch`, `GlassInput`, `GlassInputError`, `GlassDialog`, `showGlassDialog`, `GlassAccordion`, `GlassToaster`, `GlassToastController`, `GlassDateReel`

### Navigation, Chrome & Action Buttons
* `GlassScaffold`, `GlassAppBar`, `GlassSliverAppBar`, `GlassNavigationBar`, `GlassNavigationRail`, `GlassNavigationDrawer`, `GlassBottomAppBar`
* `GlassTabBar`, `GlassBreadcrumbs`, `GlassPagination`, `GlassRefreshIndicator`, `GlassSplitPane`
* `GlassIconButton`, `GlassFloatingActionButton`, `GlassSpeedDial`, `GlassFilledButton`, `GlassOutlinedButton`, `GlassTextButton`, `GlassElevatedButton`, `GlassSplitButton`, `GlassPullDownButton`

### Data Display, Media & Layout
* `GlassContainer`, `GlassAvatar`, `GlassAvatarGroup`, `GlassChip`, `GlassDivider`, `GlassBadgeOverlay`, `GlassStatusPill`
* `GlassGroupedSection`, `GlassListTile`, `GlassSwitchListTile`, `GlassCheckboxListTile`, `GlassExpansionTile`, `GlassSwipeAction`, `GlassReorderableList`
* `GlassTimeline`, `GlassStepper`, `GlassStepIndicator`, `GlassDataTable`, `GlassCarousel`, `GlassPageControl`, `GlassChart`, `GlassEmptyState`, `GlassStatCard`
* `GlassCodeBlock`, `GlassKeyValueList`, `GlassImageCard`, `GlassPricingCard`, `GlassFloatingDock`

### Forms, Pickers & Inputs
* `GlassFormSection`, `GlassFormRow`, `GlassTextArea`, `GlassPasswordField`, `GlassNumberInput`, `GlassOtpInput`, `GlassTagInput`, `GlassToggleButtons`, `GlassFilterBar`, `GlassRatingBar`, `GlassColorPicker`, `GlassCalendarPicker`, `GlassTimePickerRow`, `GlassFileDropzone`

### Feedback, Sheets & Overlays
* `GlassProgressIndicator`, `GlassActivityIndicator`, `GlassSkeletonLoader`, `GlassCallout`, `GlassBanner`, `GlassTooltip`
* `showGlassSnackBar`, `showGlassBottomSheet`, `showGlassActionSheet`, `showGlassCommandPalette`, `showGlassSideSheet`, `GlassDraggableSheet`, `GlassContextMenu`

---

## High-FPS Smoothness & Android Kotlin Optimization

`aliquid` includes low-level GPU, compositor, and Android optimizations built in:

1. **9-Tap Interleaved GLSL Frosted Kernel (`shaders/liquid_glass_lens.frag`)**: Single-pass Vogel disk blur + fused chromatic dispersion (cutting texture fetches from 24–72 down to **9 taps**) and cached SDF gradient evaluations (`heightFromDist`).
2. **Zero-Allocation Idle Compositing (`GlassLensSurface`)**: Skips all 118 uniform JNI writes and `ui.ImageFilter.shader` allocations when geometry is idle, and updates only 2 floats (`u_geom.xy`) when scrolling.
3. **`GestureBinding.instance.resamplingEnabled = true`**: Synchronizes touch pointer events to `90Hz` / `120Hz` / `144Hz` display VSync in `main()`.
4. **Android Kotlin (`MainActivity.kt`) HWC + Max Refresh Rate Lock**:
   See [`example/android/app/src/main/kotlin/.../MainActivity.kt`](example/android/app/src/main/kotlin/dev/ashlya/aliquid_example/MainActivity.kt) for full setup:
   * Locks `preferredDisplayModeId` & `Surface.setFrameRate(maxHz, FRAME_RATE_COMPATIBILITY_FIXED_SOURCE, CHANGE_FRAME_RATE_ALWAYS)` (API 30+/31+)
   * Uses `RenderMode.surface` + `TransparencyMode.opaque` (Android `SurfaceFlinger` hardware overlay fast path)
   * Clears Android window background overdraw in `onFlutterUiDisplayed()`

---

## Publishing (`pub.dev`)

```bash
cd packages/flutter
flutter analyze
flutter test
dart pub publish --dry-run
```
