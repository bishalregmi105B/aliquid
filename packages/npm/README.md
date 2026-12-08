# aliquid (by Ashlya)

> Developed by **Ashlya**

Real-time WebGL2 **Liquid Glass UI** component library and physics engine for **React 19** + **Tailwind CSS v4**, built on [`bilalgursen/liquid-glass`](https://liquidglass.onemorethink.dev/docs) with full coverage of modern web and mobile UI patterns.

---

## Installation

```bash
npm install aliquid @ui-sdk/core @ui-sdk/react
```

Wrap your app with `GlassStyles` (and optionally `GlassThemeProvider` for global defaults):

```tsx
import {
  GlassStyles,
  GlassThemeProvider,
  GlassScaffold,
  GlassAppBar,
  GlassButton,
} from 'aliquid'

export function App() {
  return (
    <GlassThemeProvider theme={{ defaultBlur: 8, defaultTint: 0.72, accent: '#0088FF' }}>
      <GlassStyles />
      <GlassScaffold appBar={<GlassAppBar title="Aliquid" />}>
        <GlassButton onClick={() => console.log('clicked')}>Get Started</GlassButton>
      </GlassScaffold>
    </GlassThemeProvider>
  )
}
```

---

## Subpath Exports
* `aliquid` — All React components, theme context, and WebGL helpers
* `aliquid/controls` — Low-level refracting canvas controls (`RangeSlider`, `Switch`, `Checkbox`, `Icon`)
* `aliquid/engine` — WebGL2 lens engine, analytical spring physics (`stepSpring`, `rubberBand`), and wave/gather orchestration

---

## Complete Component Catalog

### Engine, Theme & Physics
* `GlassLayer`, `GlassStyles`, `GlassReveal`, `GlassSwap`, `GlassLens`
* `GlassThemeProvider`, `useGlassTheme`, `GlassPopupAnchor`, `GlassPopupSurface`, `useGlassPopup`
* `gatherPage`, `leanPage`, `sweepPage`, `sweepFrom`, `pullPage`, `setGlassTempo`, `stepSpring`, `rubberBand`

### Core 21 Refracting Kit
* `GlassButton`, `GlassActionButton`, `GlassButtonGroup`, `GlassTabs`, `GlassBadge`, `GlassSlideToConfirm`, `GlassCard`
* `RangeSlider`, `Switch`, `Checkbox`, `Icon`
* `GlassSelect`, `GlassDropdownMenu`, `GlassPopover`, `GlassMenu`, `GlassSearch`, `GlassInput`, `GlassInputError`
* `GlassDialog`, `GlassAccordion`, `GlassToaster`, `GlassToast`, `toast`, `GlassDateReel`

### Navigation, Chrome & Buttons
* `GlassScaffold`, `GlassAppBar`, `GlassNavigationBar`, `GlassNavigationRail`, `GlassNavigationDrawer`, `GlassBottomAppBar`, `GlassTabBar`, `GlassBreadcrumbs`, `GlassPagination`, `GlassSplitPane`
* `GlassIconButton`, `GlassFloatingActionButton`, `GlassSpeedDial`, `GlassFilledButton`, `GlassOutlinedButton`, `GlassTextButton`, `GlassElevatedButton`, `GlassSplitButton`

### Data Display, Media & Interactive Rows
* `GlassContainer`, `GlassAvatar`, `GlassAvatarGroup`, `GlassChip`, `GlassDivider`, `GlassBadgeOverlay`, `GlassStatusPill`
* `GlassGroupedSection`, `GlassListTile`, `GlassSwitchListTile`, `GlassCheckboxListTile`, `GlassExpansionTile`, `GlassSwipeAction`
* `GlassTimeline`, `GlassStepper`, `GlassStepIndicator`, `GlassDataTable`, `GlassCarousel`, `GlassPageControl`, `GlassChart`, `GlassEmptyState`, `GlassStatCard`
* `GlassCodeBlock`, `GlassKeyValueList`, `GlassImageCard`, `GlassPricingCard`, `GlassFloatingDock`

### Extended Form Inputs & Pickers
* `GlassFormSection`, `GlassFormRow`, `GlassTextArea`, `GlassPasswordField`, `GlassNumberInput`, `GlassOtpInput`, `GlassTagInput`, `GlassToggleButtons`, `GlassFilterBar`, `GlassRatingBar`, `GlassColorPicker`, `GlassCalendarPicker`, `GlassTimePickerRow`, `GlassFileDropzone`

### Feedback, Sheets & Overlays
* `GlassProgressIndicator`, `GlassActivityIndicator`, `GlassSkeletonLoader`, `GlassCallout`, `GlassBanner`, `GlassTooltip`
* `GlassBottomSheet`, `GlassActionSheet`, `GlassCommandPalette`, `GlassSideSheet`, `GlassDraggableSheet`, `GlassContextMenu`

---

## Build & Publish

```bash
cd packages/npm
npm install
npm run build
npm pack --dry-run
npm publish --access public
```
