import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:aliquid/aliquid.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Synchronize pointer events with 90Hz/120Hz/144Hz display VSync phase.
  GestureBinding.instance.resamplingEnabled = true;
  await GlassShaders.ensureLoaded();
  runApp(const LiquidGlassShowcaseApp());
}

class LiquidGlassShowcaseApp extends StatefulWidget {
  const LiquidGlassShowcaseApp({super.key});

  @override
  State<LiquidGlassShowcaseApp> createState() => _LiquidGlassShowcaseAppState();
}

class _LiquidGlassShowcaseAppState extends State<LiquidGlassShowcaseApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Liquid Glass UI Showcase',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      home: ShowcaseHome(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: () {
          setState(() {
            _themeMode = _themeMode == ThemeMode.dark
                ? ThemeMode.light
                : ThemeMode.dark;
          });
        },
      ),
    );
  }
}

class ShowcaseHome extends StatefulWidget {
  const ShowcaseHome({
    required this.isDark,
    required this.onToggleTheme,
    super.key,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<ShowcaseHome> createState() => _ShowcaseHomeState();
}

class _ShowcaseHomeState extends State<ShowcaseHome> {
  final _toaster = GlassToastController();
  final _gatherKey = GlobalKey<GlassGatherScopeState>();

  int _navIndex = 0;
  int _topSubTab = 0;
  int _page = 2;
  int _currentStep = 1;
  String _tab = 'week';
  double _slider = 55;
  bool _notifications = true;
  bool _remember = true;
  bool _haptics = true;
  bool _dispersion = true;
  String _radio = 'auto';
  String _role = 'designer';
  bool _pinned = true;
  int _quantity = 3;
  int _rating = 4;
  Color _accentChoice = const Color(0xFF0088FF);
  List<String> _tags = const ['Impeller', 'iOS 26', 'Flutter'];
  Set<String> _toggles = {'impeller', 'spring'};
  Set<String> _filters = {'All'};
  int _dockIndex = 0;
  String? _pickedFile;
  TimeOfDay _pickedTime = const TimeOfDay(hour: 9, minute: 30);
  DateTime _pickedDate = DateTime(2026, 12, 10, 9, 30);
  DateTime _calendarDate = DateTime(2026, 12, 10);
  String? _inputError;
  final int _actionReset = 0;

  static const _destinations = [
    GlassNavDestination(
      icon: Icon(Icons.tune_rounded),
      selectedIcon: Icon(Icons.tune_rounded),
      label: 'Controls',
    ),
    GlassNavDestination(
      icon: Icon(Icons.edit_note_rounded),
      label: 'Forms',
    ),
    GlassNavDestination(
      icon: Icon(Icons.explore_outlined),
      selectedIcon: Icon(Icons.explore_rounded),
      label: 'Nav',
    ),
    GlassNavDestination(
      icon: Icon(Icons.dashboard_outlined),
      selectedIcon: Icon(Icons.dashboard_rounded),
      label: 'Display',
    ),
    GlassNavDestination(
      icon: Icon(Icons.layers_outlined),
      selectedIcon: Icon(Icons.layers_rounded),
      label: 'Overlays',
      badge: '6',
    ),
  ];

  @override
  void dispose() {
    _toaster.dispose();
    super.dispose();
  }

  void _openCommands() {
    showGlassCommandPalette(
      context: context,
      commands: [
        GlassCommand(
          label: 'Switch to Controls',
          shortcut: '⌘1',
          icon: const Icon(Icons.tune_rounded, size: 18),
          onSelect: () => setState(() => _navIndex = 0),
        ),
        GlassCommand(
          label: 'Switch to Forms & Pickers',
          shortcut: '⌘2',
          icon: const Icon(Icons.edit_note_rounded, size: 18),
          onSelect: () => setState(() => _navIndex = 1),
        ),
        GlassCommand(
          label: 'Switch to Data & Display',
          shortcut: '⌘4',
          icon: const Icon(Icons.dashboard_rounded, size: 18),
          onSelect: () => setState(() => _navIndex = 3),
        ),
        GlassCommand(
          label: 'Toggle Light / Dark Glass',
          shortcut: '⌘T',
          icon: Icon(
            widget.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            size: 18,
          ),
          onSelect: widget.onToggleTheme,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassTheme(
      data: GlassThemeData(
        lightTokens: GlassTokens.light.copyWith(accent: _accentChoice),
        darkTokens: GlassTokens.dark.copyWith(accent: _accentChoice),
      ),
      child: GlassGatherScope(
        key: _gatherKey,
        child: GlassToaster(
          controller: _toaster,
          child: GlassCohesionScope(
            child: GlassScaffold(
            background: _BackdropWallpaper(isDark: widget.isDark),
            appBar: GlassAppBar(
              title: const Text('Liquid Glass UI'),
              actions: [
                GlassIconButton(
                  size: GlassButtonSize.sm,
                  icon: const Icon(Icons.search_rounded),
                  tooltip: 'Command Palette',
                  onPressed: _openCommands,
                ),
                const SizedBox(width: 6),
                GlassIconButton(
                  size: GlassButtonSize.sm,
                  icon: Icon(
                    widget.isDark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                  ),
                  tooltip: 'Theme Sweep',
                  onPressed: () {
                    _gatherKey.currentState?.sweep(
                      from: GlassSweepFrom.center,
                      origin: MediaQuery.sizeOf(context).center(Offset.zero),
                      onReveal: widget.onToggleTheme,
                    );
                  },
                ),
              ],
            ),
            drawer: GlassNavigationDrawer(
              destinations: _destinations,
              selectedIndex: _navIndex,
              onDestinationSelected: (i) {
                setState(() => _navIndex = i);
                Navigator.of(context).pop();
              },
              header: Row(
                children: [
                  const GlassAvatar(
                    initials: 'LG',
                    statusColor: Color(0xFF22C55E),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Liquid Glass UI',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: GlassTokens.of(context).text,
                          ),
                        ),
                        Text(
                          'iOS 26 Impeller Kit',
                          style: TextStyle(
                            fontSize: 12,
                            color: GlassTokens.of(context).textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              footer: const GlassBadge('Impeller GLSL v1.0'),
            ),
            bottomNavigationBar: GlassNavigationBar(
              destinations: _destinations,
              selectedIndex: _navIndex,
              onDestinationSelected: (i) => setState(() => _navIndex = i),
            ),
            floatingActionButton: GlassFloatingActionButton(
              icon: const Icon(Icons.bolt_rounded),
              label: 'Quick Sheet',
              onPressed: () {
                showGlassBottomSheet<void>(
                  context: context,
                  builder: (ctx) => Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quick Liquid Actions',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: GlassTokens.of(ctx).text,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Refracting backdrop sheet rendered cleanly with frosted edge optics.',
                          style: TextStyle(color: GlassTokens.of(ctx).textMuted),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            GlassTextButton(
                              label: 'Dismiss',
                              onPressed: () => Navigator.pop(ctx),
                            ),
                            const SizedBox(width: 8),
                            GlassFilledButton(
                              label: 'Push Toast',
                              icon: const Icon(Icons.notifications_active_rounded),
                              onPressed: () {
                                Navigator.pop(ctx);
                                _toaster.success(
                                  'Triggered from Bottom Sheet',
                                  description: 'Liquid physics running live on ADB.',
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            body: GlassRefreshIndicator(
              onRefresh: () async {
                await Future<void>.delayed(const Duration(milliseconds: 500));
                _toaster.success('Refreshed showcase');
              },
              child: switch (_navIndex) {
                0 => _buildControlsTab(),
                1 => _buildFormsTab(),
                2 => _buildNavigationTab(),
                3 => _buildDisplayTab(),
                _ => _buildOverlaysTab(),
              },
            ),
          ),
        ),
      ),
    ),
    );
  }

  EdgeInsets _scrollPadding(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return EdgeInsets.fromLTRB(20, top + 96, 20, 128);
  }

  Widget _buildControlsTab() {
    return ListView(
      padding: _scrollPadding(context),
      children: [
        _section('01–04 · Press, Merge, Travel & Flow', [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GlassButton(
                label: 'Get Started',
                icon: const Icon(Icons.arrow_forward_rounded),
                onPressed: () {
                  _toaster.success(
                    'GlassButton pressed',
                    description: 'Swell + pointer light + pull.',
                  );
                },
              ),
              GlassButton(
                label: 'Tinted',
                material: GlassMaterial.tinted,
                color: _accentChoice,
                onPressed: () {},
              ),
              GlassActionButton(
                key: ValueKey(_actionReset),
                label: 'Deploy',
                pendingLabel: 'Deploying',
                successLabel: 'Deployed',
                onAction: () =>
                    Future<void>.delayed(const Duration(milliseconds: 900)),
              ),
              const GlassBadge('Live 26'),
            ],
          ),
          const SizedBox(height: 16),
          GlassTabs<String>(
            value: _tab,
            onValueChange: (v) => setState(() => _tab = v),
            options: const [
              GlassTabOption(value: 'day', label: 'Day'),
              GlassTabOption(value: 'week', label: 'Week'),
              GlassTabOption(value: 'month', label: 'Month'),
            ],
          ),
        ]),
        _section('05–06 · Drag & Hold', [
          GlassSlideToConfirm(
            label: 'Slide to confirm',
            pendingLabel: 'Sending',
            successLabel: 'Sent',
            resetAfter: const Duration(seconds: 2),
            onConfirm: () =>
                Future<void>.delayed(const Duration(milliseconds: 800)),
          ),
          const SizedBox(height: 16),
          const GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GlassCard',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 6),
                Text(
                  'Radial rim refraction + 1.5x saturation + multi-layer depth shadow.',
                ),
              ],
            ),
          ),
        ]),
        _section('07–09 · Slide, Flip & Tick', [
          GlassRangeSlider(
            label: 'Volume',
            value: _slider,
            startIcon: const Icon(Icons.volume_mute_rounded),
            endIcon: const Icon(Icons.volume_up_rounded),
            onChanged: (v) => setState(() => _slider = v),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 24,
            runSpacing: 12,
            children: [
              GlassSwitch(
                label: 'Notifications',
                value: _notifications,
                onChanged: (v) => setState(() => _notifications = v),
              ),
              GlassCheckbox(
                label: 'Remember device',
                checked: _remember,
                onChanged: (v) => setState(() => _remember = v),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GlassRadioGroup<String>(
            value: _radio,
            onChanged: (v) => setState(() => _radio = v),
            options: const [
              (value: 'auto', label: 'Adaptive Impeller', description: null),
              (value: 'frost', label: 'Heavy Frost', description: null),
            ],
          ),
        ]),
      ],
    );
  }

  Widget _buildFormsTab() {
    return ListView(
      padding: _scrollPadding(context),
      children: [
        _section('Search, Inputs & Extended Pickers', [
          GlassSearch(
            layers: const [
              GlassSearchLayer(
                value: 'apps',
                label: 'Apps',
                icon: Icon(Icons.apps_rounded),
                items: [
                  GlassSearchItem(
                    value: 'notes',
                    label: 'Notes',
                    description: 'Apple Notes workspace',
                  ),
                  GlassSearchItem(
                    value: 'music',
                    label: 'Music',
                    description: 'Spatial Audio',
                  ),
                ],
              ),
              GlassSearchLayer(
                value: 'files',
                label: 'Files',
                icon: Icon(Icons.folder_outlined),
                items: [
                  GlassSearchItem(value: 'spec', label: 'GlassSpec.pdf'),
                ],
              ),
            ],
            onAction: (item, layer) {
              _toaster.show(
                title: 'Opened ${item.label}',
                description: 'From ${layer.label}',
              );
            },
          ),
          const SizedBox(height: 14),
          GlassFormSection(
            header: 'ACCOUNT & PREFERENCES',
            footer: 'All inputs inherit GlassOptics & adaptive text tone.',
            children: [
              GlassInput(
                placeholder: 'Enter email',
                errorText: _inputError,
                start: const Icon(Icons.mail_outline_rounded),
                onSubmitted: (val) {
                  setState(() {
                    _inputError = val.contains('@')
                        ? null
                        : 'Enter a valid email address.';
                  });
                },
              ),
              const GlassPasswordField(
                label: 'Passcode',
                placeholder: 'Enter secret',
              ),
              const GlassTextArea(
                label: 'Release Notes',
                placeholder: 'Describe this release...',
              ),
              GlassFormRow(
                label: 'Quantity',
                child: GlassNumberInput(
                  value: _quantity,
                  onChanged: (v) => setState(() => _quantity = v),
                ),
              ),
              GlassFormRow(
                label: 'Security Code',
                child: GlassOtpInput(
                  length: 4,
                  onCompleted: (code) => _toaster.success('OTP Verified: $code'),
                ),
              ),
              GlassFormRow(
                label: 'Tags',
                stacked: true,
                child: GlassTagInput(
                  tags: _tags,
                  onChanged: (t) => setState(() => _tags = t),
                ),
              ),
              GlassFormRow(
                label: 'Quality Rating',
                child: GlassRatingBar(
                  rating: _rating,
                  onChanged: (r) => setState(() => _rating = r),
                ),
              ),
              GlassFormRow(
                label: 'Tint Color',
                stacked: true,
                child: GlassColorPicker(
                  selectedColor: _accentChoice,
                  onChanged: (c) => setState(() => _accentChoice = c),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GlassTimePickerRow(
            time: _pickedTime,
            onChanged: (t) => setState(() => _pickedTime = t),
          ),
          const SizedBox(height: 12),
          GlassFileDropzone(
            fileName: _pickedFile,
            onPickPressed: () => setState(() => _pickedFile = 'design_tokens.json'),
            onClear: () => setState(() => _pickedFile = null),
          ),
          const SizedBox(height: 12),
          GlassCalendarPicker(
            selectedDate: _calendarDate,
            onChanged: (d) => setState(() => _calendarDate = d),
          ),
          const SizedBox(height: 16),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Center(
              child: GlassDateReel(
                value: _pickedDate,
                onChanged: (d) => setState(() => _pickedDate = d),
              ),
            ),
          ),
        ]),
      ],
    );
  }

  Widget _buildNavigationTab() {
    return ListView(
      padding: _scrollPadding(context),
      children: [
        _section('Buttons & Material Parity', [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GlassFilledButton(
                label: 'Filled',
                icon: const Icon(Icons.check_rounded),
                onPressed: () {},
              ),
              GlassOutlinedButton(
                label: 'Outlined',
                icon: const Icon(Icons.layers_rounded),
                onPressed: () {},
              ),
              GlassTextButton(
                label: 'Text Button',
                onPressed: () {},
              ),
              GlassElevatedButton(
                label: 'Elevated',
                icon: const Icon(Icons.auto_awesome_rounded),
                onPressed: () {},
              ),
              GlassSplitButton(
                label: 'Publish',
                icon: const Icon(Icons.cloud_upload_outlined),
                onPressed: () => _toaster.success('Publishing build...'),
                onMenuPressed: _openCommands,
              ),
              GlassIconButton(
                icon: const Icon(Icons.favorite_rounded),
                selected: _pinned,
                onPressed: () => setState(() => _pinned = !_pinned),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GlassButtonGroup(
            children: [
              GlassButtonGroupItem(
                icon: const Icon(Icons.archive_outlined),
                reveal: 'Archive',
                onPressed: () {},
              ),
              const GlassButtonGroupSeparator(),
              GlassButtonGroupItem(label: 'Share', onPressed: () {}),
              const GlassButtonGroupSeparator(),
              const GlassButtonGroupText('3'),
            ],
          ),
        ]),
        _section('Tabs, Breadcrumbs, Pagination & Rail', [
          GlassTabBar(
            tabs: const ['All', 'Shaders', 'Controls', 'Tokens'],
            selectedIndex: _topSubTab,
            onChanged: (i) => setState(() => _topSubTab = i),
          ),
          const SizedBox(height: 12),
          GlassBreadcrumbs(
            items: const ['Workspace', 'Packages', 'LiquidGlassUI'],
            onTap: (i) => _toaster.show(title: 'Navigated level $i'),
          ),
          const SizedBox(height: 12),
          GlassPagination(
            pageCount: 5,
            currentPage: _page,
            onPageChanged: (p) => setState(() => _page = p),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: Row(
              children: [
                GlassNavigationRail(
                  destinations: _destinations.take(4).toList(),
                  selectedIndex: _navIndex.clamp(0, 3),
                  onDestinationSelected: (i) => setState(() => _navIndex = i),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlassEmptyState(
                    icon: const Icon(Icons.view_sidebar_rounded, size: 36),
                    title: 'Side Navigation Rail',
                    description: 'Pair with GlassScaffold for tablets & foldables.',
                    action: GlassButton(
                      size: GlassButtonSize.sm,
                      label: 'Command Palette',
                      onPressed: _openCommands,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ]),
      ],
    );
  }

  Widget _buildDisplayTab() {
    return ListView(
      padding: _scrollPadding(context),
      children: [
        _section('KPI Cards, Chips, Avatar & Chart', [
          const Row(
            children: [
              Expanded(
                child: GlassStatCard(
                  label: 'Frame Rate',
                  value: '120 FPS',
                  delta: '+99.8% Impeller',
                  icon: Icon(Icons.speed_rounded),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: GlassStatCard(
                  label: 'Widgets',
                  value: '60+',
                  delta: 'Full Parity',
                  icon: Icon(Icons.widgets_rounded),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              GlassChip(
                label: 'Refraction',
                selected: true,
                onPressed: () {},
              ),
              GlassChip(
                label: 'Chromatic RGB',
                avatar: const Icon(Icons.blur_on_rounded, size: 14),
                onPressed: () {},
              ),
              GlassChip(
                label: 'Removable',
                onDeleted: () {},
              ),
            ],
          ),
          const SizedBox(height: 14),
          const GlassChart(
            title: 'Weekly Glass Frame Latency (ms)',
            points: [
              GlassChartPoint(label: 'Mon', value: 6.2),
              GlassChartPoint(label: 'Tue', value: 5.8),
              GlassChartPoint(label: 'Wed', value: 4.9),
              GlassChartPoint(label: 'Thu', value: 5.1),
              GlassChartPoint(label: 'Fri', value: 4.4),
            ],
          ),
        ]),
        _section('Grouped Lists, Timeline, Stepper, Table & Carousel', [
          GlassGroupedSection(
            header: 'OPTICAL ENGINE',
            children: [
              const GlassListTile(
                leading: GlassAvatar(initials: 'IR'),
                title: Text('Impeller Runtime'),
                subtitle: Text('SKSL + Vulkan / GLES IPLR Shaders'),
                showChevron: true,
              ),
              const GlassDivider(indent: 68),
              GlassSwitchListTile(
                title: const Text('Haptic Refraction'),
                subtitle: const Text('Micro-spring pull response'),
                value: _haptics,
                onChanged: (v) => setState(() => _haptics = v),
              ),
              const GlassDivider(indent: 16),
              GlassCheckboxListTile(
                title: const Text('Chromatic Dispersion'),
                value: _dispersion,
                onChanged: (v) => setState(() => _dispersion = v),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const GlassTimeline(
            items: [
              GlassTimelineItem(
                title: 'GLSL Shaders Compiled',
                subtitle: 'liquid_glass_lens, gather, wave',
                timestamp: '09:00',
                completed: true,
              ),
              GlassTimelineItem(
                title: '60+ Cross-Platform Widgets',
                subtitle: 'Material + Cupertino parity on GlassLayer',
                timestamp: '09:45',
                completed: true,
              ),
            ],
          ),
          const SizedBox(height: 16),
          GlassStepper(
            steps: const [
              GlassStepData(
                title: 'Install Package',
                subtitle: 'Add aliquid to pubspec.yaml',
                content: Text('Shaders bundle automatically in Flutter builds.'),
              ),
              GlassStepData(
                title: 'Wrap App in GlassScaffold',
                subtitle: 'Use floating bars and navigation docks',
                content: Text('Pixels bend seamlessly beneath translucent bars.'),
              ),
            ],
            currentStep: _currentStep,
            onStepTapped: (i) => setState(() => _currentStep = i),
          ),
          const SizedBox(height: 16),
          const GlassDataTable(
            columns: [
              GlassDataColumn(label: 'Widget'),
              GlassDataColumn(label: 'Backend'),
              GlassDataColumn(label: 'Size', numeric: true),
            ],
            rows: [
              [Text('GlassLayer'), Text('IPLR SDF'), Text('Auto')],
              [Text('GlassCard'), Text('Radial 1.5x'), Text('Flex')],
              [Text('GlassSearch'), Text('Bud Chain'), Text('Bar')],
            ],
          ),
          const SizedBox(height: 16),
          const GlassCarousel(
            height: 120,
            items: [
              GlassCard(
                child: Center(
                  child: Text('Carousel 1 · Real-Time Fresnel Rim'),
                ),
              ),
              GlassCard(
                child: Center(
                  child: Text('Carousel 2 · Spring Cohesive Pills'),
                ),
              ),
              GlassCard(
                child: Center(
                  child: Text('Carousel 3 · Adaptive Tone Reading'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GlassStepIndicator(currentStep: _currentStep + 1, totalSteps: 4),
          const SizedBox(height: 12),
          const Row(
            children: [
              GlassStatusPill(label: 'Vulkan Active'),
              SizedBox(width: 10),
              GlassBadgeOverlay(
                count: 5,
                child: GlassAvatar(initials: 'UI'),
              ),
              Spacer(),
              GlassAvatarGroup(
                maxVisible: 3,
                avatars: [
                  GlassAvatar(initials: 'AR'),
                  GlassAvatar(initials: 'BG'),
                  GlassAvatar(initials: 'JK'),
                  GlassAvatar(initials: 'MS'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          GlassFilterBar(
            filters: const ['All', 'Impeller', 'Material', 'Web', 'Mobile'],
            selected: _filters,
            onToggle: (f) => setState(() => _filters = {f}),
            onClear: () => setState(() => _filters = {}),
          ),
          const SizedBox(height: 12),
          GlassToggleButtons<String>(
            options: const [
              (value: 'impeller', label: 'Impeller', icon: null),
              (value: 'spring', label: 'Springs', icon: null),
              (value: 'cohesion', label: 'Cohesion', icon: null),
            ],
            selected: _toggles,
            onChanged: (next) => setState(() => _toggles = next),
          ),
          const SizedBox(height: 12),
          const GlassImageCard(
            media: ColoredBox(color: Color(0xFF0A84FF)),
            title: 'Liquid Glass Hero Media',
            subtitle: 'Frosted overlay caption + pill badge',
            badge: GlassBadge('HD'),
          ),
          const SizedBox(height: 12),
          const GlassKeyValueList(
            header: 'RUNTIME DIAGNOSTICS',
            items: [
              GlassPropertyItem(label: 'Renderer', value: 'Impeller Vulkan', copyable: true),
              GlassPropertyItem(label: 'Widgets', value: '90+ Components'),
            ],
          ),
          const SizedBox(height: 12),
          const GlassCodeBlock(
            title: 'Quick Start',
            code: 'GlassTheme(data: GlassThemeData(defaultBlur: 8), child: ...)',
          ),
          const SizedBox(height: 12),
          GlassExpansionTile(
            title: const Text('Expandable Details'),
            subtitle: const Text('Tap to reveal specs'),
            children: const [
              Text('Full iOS 26 refraction & Material parity across 90+ components.'),
            ],
          ),
          const SizedBox(height: 12),
          GlassPricingCard(
            plan: 'Enterprise Glass',
            price: r'$49',
            badge: 'Max Flex',
            highlighted: true,
            features: const ['All 90+ UI widgets', 'Global GlassTheme', 'GLSL + WebGL2'],
            ctaLabel: 'Select Plan',
            onSelected: () => _toaster.success('Plan selected'),
          ),
          const SizedBox(height: 14),
          Center(
            child: GlassFloatingDock(
              selectedIndex: _dockIndex,
              items: [
                GlassDockItem(
                  icon: const Icon(Icons.home_rounded),
                  label: 'Home',
                  onPressed: () => setState(() => _dockIndex = 0),
                ),
                GlassDockItem(
                  icon: const Icon(Icons.mail_rounded),
                  label: 'Inbox',
                  badgeCount: 3,
                  onPressed: () => setState(() => _dockIndex = 1),
                ),
                GlassDockItem(
                  icon: const Icon(Icons.settings_rounded),
                  label: 'Settings',
                  onPressed: () => setState(() => _dockIndex = 2),
                ),
              ],
            ),
          ),
        ]),
      ],
    );
  }

  Widget _buildOverlaysTab() {
    return ListView(
      padding: _scrollPadding(context),
      children: [
        _section('Popups, Sheets, Dialogs, Progress & Context Menus', [
          GlassBanner(
            leading: const Icon(Icons.auto_awesome_rounded),
            content: const Text('Liquid Glass shaders active on Impeller.'),
            actions: [
              GlassTextButton(
                label: 'Cmd⌘K',
                size: GlassButtonSize.sm,
                onPressed: _openCommands,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const GlassProgressIndicator(
            value: 0.78,
            label: 'Shader Cache Warmup',
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              GlassProgressIndicator(
                value: 0.72,
                style: GlassProgressStyle.circular,
              ),
              SizedBox(width: 16),
              GlassActivityIndicator(),
              SizedBox(width: 16),
              Expanded(child: GlassSkeletonLoader(height: 22)),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              GlassSelect<String>(
                width: 170,
                value: _role,
                onChanged: (v) => setState(() => _role = v),
                options: const [
                  GlassSelectOption(value: 'designer', label: 'Designer'),
                  GlassSelectOption(value: 'engineer', label: 'Engineer'),
                  GlassSelectOption(value: 'lead', label: 'Tech Lead'),
                ],
              ),
              GlassDropdownMenu(
                triggerLabel: 'Options',
                items: [
                  GlassMenuAction(
                    label: 'Rename',
                    icon: const Icon(Icons.edit_rounded),
                    onSelect: () {},
                  ),
                  const GlassMenuDivider(),
                  GlassMenuAction(
                    label: 'Delete',
                    icon: const Icon(Icons.delete_outline_rounded),
                    destructive: true,
                    onSelect: () {},
                  ),
                ],
              ),
              GlassPopover(
                triggerLabel: 'Popover',
                title: 'Remind me',
                description: 'Choose when to notify.',
                contentBuilder: (_, close) => GlassButton(
                  label: 'Tomorrow morning',
                  onPressed: close,
                ),
              ),
              GlassMenu(
                trigger: const Icon(Icons.more_horiz_rounded),
                items: [
                  const GlassMenuHeading('Workspace'),
                  GlassMenuCheckbox(
                    label: 'Pinned',
                    checked: _pinned,
                    onChanged: (v) => setState(() => _pinned = v),
                  ),
                  GlassMenuAction(
                    label: 'Save',
                    shortcut: '⌘S',
                    onSelect: () {},
                  ),
                ],
              ),
              GlassTooltip(
                message: 'Refractive Hint',
                child: GlassButton(
                  label: 'Action Sheet',
                  onPressed: () {
                    showGlassActionSheet(
                      context: context,
                      title: 'Export Snapshot',
                      message: 'Choose destination format',
                      actions: [
                        GlassActionSheetItem(
                          label: 'Share AirDrop',
                          icon: const Icon(Icons.ios_share_rounded),
                          onPressed: () => _toaster.success('Shared'),
                        ),
                        GlassActionSheetItem(
                          label: 'Delete Draft',
                          destructive: true,
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () {},
                        ),
                      ],
                    );
                  },
                ),
              ),
              GlassButton(
                label: 'Open Dialog',
                onPressed: () {
                  showGlassDialog<void>(
                    context: context,
                    title: 'Rename Board',
                    description: 'Everyone on the team will see the new name.',
                    actions: [
                      GlassDialogAction(
                        label: 'Cancel',
                        onPressed: () => Navigator.pop(context),
                      ),
                      GlassDialogAction(
                        label: 'Save',
                        variant: GlassDialogActionVariant.solid,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  );
                },
              ),
              GlassButton(
                label: 'SnackBar',
                onPressed: () => showGlassSnackBar(
                  context,
                  message: 'Saved to Liquid Cloud',
                  actionLabel: 'Undo',
                  onAction: () {},
                ),
              ),
              GlassButton(
                label: 'Side Sheet',
                onPressed: () => showGlassSideSheet<void>(
                  context: context,
                  builder: (ctx) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Inspector Drawer',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: GlassTokens.of(ctx).text,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const GlassCallout(
                        title: 'Flexible Layout',
                        description: 'Slide-over Liquid Glass side panel for tablet & web.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const GlassCallout(
            title: 'Adaptive Theme & Optics',
            description: 'Customize colors, blur, tint, and optics globally with GlassTheme.',
            tone: GlassStatusTone.success,
          ),
          const SizedBox(height: 16),
          GlassContextMenu(
            actions: [
              GlassActionSheetItem(
                label: 'Duplicate Card',
                icon: const Icon(Icons.copy_rounded),
                onPressed: () => _toaster.success('Duplicated'),
              ),
              GlassActionSheetItem(
                label: 'Inspect Shader',
                icon: const Icon(Icons.code_rounded),
                onPressed: () => _toaster.show(title: 'IPLR Active'),
              ),
            ],
            child: const GlassCard(
              child: Text(
                'Long-press this GlassCard to trigger GlassContextMenu.',
              ),
            ),
          ),
          const SizedBox(height: 16),
          const GlassAccordion(
            variant: GlassAccordionVariant.tiles,
            initialOpen: {'impeller'},
            items: [
              GlassAccordionItemData(
                value: 'impeller',
                title: 'How does Impeller refraction work?',
                content: Text(
                  'BackdropFilter + ImageFilter.shader reads live pixels beneath the widget with chromatic RGB dispersion and Fresnel rim light.',
                ),
              ),
              GlassAccordionItemData(
                value: 'fallback',
                title: 'What about Skia or Web?',
                content: Text(
                  'Automatically falls back to BackdropFilter blur and CustomPaint highlights.',
                ),
              ),
            ],
          ),
        ]),
      ],
    );
  }

  Widget _section(String title, List<Widget> children) {
    final tokens = GlassTokens.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
                color: tokens.textMuted,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _BackdropWallpaper extends StatelessWidget {
  const _BackdropWallpaper({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        isComplex: true,
        willChange: false,
        painter: _WallpaperPainter(isDark: isDark),
      ),
    );
  }
}

class _WallpaperPainter extends CustomPainter {
  const _WallpaperPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final base = isDark ? const Color(0xFF101218) : const Color(0xFFE9ECF2);
    canvas.drawRect(Offset.zero & size, Paint()..color = base);

    final blobs = isDark
        ? [
            (const Offset(0.18, 0.14), 190.0, const Color(0xAA0A84FF)),
            (const Offset(0.82, 0.24), 210.0, const Color(0xAAAF52DE)),
            (const Offset(0.25, 0.56), 220.0, const Color(0xAAFF375F)),
            (const Offset(0.78, 0.78), 240.0, const Color(0xAA30D158)),
          ]
        : [
            (const Offset(0.18, 0.14), 190.0, const Color(0x993291FF)),
            (const Offset(0.82, 0.24), 210.0, const Color(0x99FF6B6B)),
            (const Offset(0.25, 0.56), 220.0, const Color(0x99F59E0B)),
            (const Offset(0.78, 0.78), 240.0, const Color(0x9910B981)),
          ];

    for (final (rel, r, color) in blobs) {
      final center = Offset(size.width * rel.dx, size.height * rel.dy);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 65),
      );
    }

    final linePaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.05)
      ..strokeWidth = 1.5;
    for (var y = 0.0; y < size.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 40), linePaint);
    }
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      canvas.drawCircle(
        Offset(
          size.width * 0.5 + math.cos(angle) * 140,
          size.height * 0.45 + math.sin(angle) * 260,
        ),
        12,
        Paint()
          ..color =
              (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WallpaperPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
