import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aliquid/aliquid.dart';

void main() {
  testWidgets('Core glass buttons, tabs, badge, card, and controls render',
      (tester) async {
    var pressed = false;
    var tab = 'week';
    var sliderVal = 40.0;
    var switchVal = false;
    var checked = true;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: StatefulBuilder(
              builder: (context, setState) {
                return GlassCohesionScope(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GlassButton(
                        label: 'Get Started',
                        icon: const Icon(Icons.arrow_forward_rounded),
                        onPressed: () => setState(() => pressed = true),
                      ),
                      const SizedBox(height: 12),
                      GlassActionButton(
                        label: 'Deploy',
                        pendingLabel: 'Deploying',
                        successLabel: 'Deployed',
                        onAction: () async {},
                      ),
                      const SizedBox(height: 12),
                      GlassTabs<String>(
                        value: tab,
                        onValueChange: (v) => setState(() => tab = v),
                        options: const [
                          GlassTabOption(value: 'day', label: 'Day'),
                          GlassTabOption(value: 'week', label: 'Week'),
                          GlassTabOption(value: 'month', label: 'Month'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const GlassBadge('New'),
                      const SizedBox(height: 12),
                      GlassSlideToConfirm(
                        label: 'Slide to confirm',
                        onConfirm: () async {},
                      ),
                      const SizedBox(height: 12),
                      const GlassCard(
                        child: Text('Liquid Glass Card'),
                      ),
                      const SizedBox(height: 12),
                      GlassRangeSlider(
                        label: 'Volume',
                        value: sliderVal,
                        onChanged: (v) => setState(() => sliderVal = v),
                      ),
                      const SizedBox(height: 12),
                      GlassSwitch(
                        label: 'Notifications',
                        value: switchVal,
                        onChanged: (v) => setState(() => switchVal = v),
                      ),
                      const SizedBox(height: 12),
                      GlassCheckbox(
                        label: 'Remember device',
                        checked: checked,
                        onChanged: (v) => setState(() => checked = v),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Deploy'), findsOneWidget);
    expect(find.text('Week'), findsOneWidget);
    expect(find.text('Liquid Glass Card'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pump();
    expect(pressed, isTrue);

    await tester.tap(find.text('Notifications'));
    await tester.pump();
    expect(switchVal, isTrue);
  });

  testWidgets('Overlay, search, input, accordion, toast, and date reel render',
      (tester) async {
    final toaster = GlassToastController();
    addTearDown(toaster.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: GlassGatherScope(
          child: GlassToaster(
            controller: toaster,
            child: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GlassButtonGroup(
                      children: [
                        GlassButtonGroupItem(
                          label: 'Archive',
                          onPressed: () {},
                        ),
                        const GlassButtonGroupSeparator(),
                        GlassButtonGroupItem(
                          label: 'Report',
                          onPressed: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GlassSelect<String>(
                      label: 'Role',
                      value: 'admin',
                      options: const [
                        GlassSelectOption(value: 'admin', label: 'Admin'),
                        GlassSelectOption(value: 'editor', label: 'Editor'),
                      ],
                      onChanged: (_) {},
                    ),
                    const SizedBox(height: 12),
                    GlassInput(
                      placeholder: 'Email',
                      onChanged: (_) {},
                    ),
                    const SizedBox(height: 12),
                    const GlassSearch(
                      layers: [
                        GlassSearchLayer(
                          value: 'apps',
                          label: 'Apps',
                          icon: Icon(Icons.apps_rounded),
                          items: [
                            GlassSearchItem(value: 'notes', label: 'Notes'),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const GlassAccordion(
                      variant: GlassAccordionVariant.tiles,
                      items: [
                        GlassAccordionItemData(
                          value: 'q1',
                          title: 'What is Liquid Glass?',
                          content: Text('Real-time refractive UI.'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GlassDateReel(
                      mode: GlassDateReelMode.date,
                      value: DateTime(2026, 12, 10),
                      onChanged: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Archive'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('What is Liquid Glass?'), findsOneWidget);

    await tester.tap(find.text('What is Liquid Glass?'));
    await tester.pumpAndSettle();
    expect(find.text('Real-time refractive UI.'), findsOneWidget);

    toaster.success('Saved', description: 'All changes synced');
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
    toaster.clear();
    await tester.pump();
  });

  testWidgets('Full navigation, buttons, and Scaffold layout render & interact',
      (tester) async {
    var navIndex = 0;
    var page = 1;
    var tabIndex = 0;
    var fabClicks = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return GlassScaffold(
              appBar: GlassAppBar(
                title: const Text('Liquid Showcase'),
                actions: [
                  GlassIconButton(
                    icon: const Icon(Icons.search_rounded),
                    onPressed: () {},
                  ),
                ],
                bottom: GlassTabBar(
                  tabs: const ['Overview', 'Activity', 'Settings'],
                  selectedIndex: tabIndex,
                  onChanged: (i) => setState(() => tabIndex = i),
                ),
              ),
              drawer: GlassNavigationDrawer(
                destinations: const [
                  GlassNavDestination(
                    icon: Icon(Icons.home_outlined),
                    label: 'Home',
                  ),
                  GlassNavDestination(
                    icon: Icon(Icons.layers_outlined),
                    label: 'Components',
                  ),
                ],
                selectedIndex: navIndex,
                onDestinationSelected: (i) => setState(() => navIndex = i),
              ),
              floatingActionButton: GlassFloatingActionButton(
                icon: const Icon(Icons.add_rounded),
                label: 'New',
                onPressed: () => setState(() => fabClicks++),
              ),
              bottomNavigationBar: GlassNavigationBar(
                destinations: const [
                  GlassNavDestination(
                    icon: Icon(Icons.tune_rounded),
                    label: 'Controls',
                  ),
                  GlassNavDestination(
                    icon: Icon(Icons.dashboard_rounded),
                    label: 'Display',
                  ),
                ],
                selectedIndex: navIndex,
                onDestinationSelected: (i) => setState(() => navIndex = i),
              ),
              body: ListView(
                padding: const EdgeInsets.fromLTRB(16, 130, 16, 100),
                children: [
                  const GlassBreadcrumbs(items: ['Root', 'UI', 'Kit']),
                  const SizedBox(height: 12),
                  GlassPagination(
                    pageCount: 3,
                    currentPage: page,
                    onPageChanged: (p) => setState(() => page = p),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      GlassFilledButton(label: 'Filled', onPressed: () {}),
                      GlassOutlinedButton(label: 'Outlined', onPressed: () {}),
                      GlassTextButton(label: 'TextOnly', onPressed: () {}),
                      GlassElevatedButton(label: 'Elevated', onPressed: () {}),
                      GlassSplitButton(
                        label: 'Share',
                        onPressed: () {},
                        onMenuPressed: () {},
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Liquid Showcase'), findsOneWidget);
    expect(find.text('Filled'), findsOneWidget);
    expect(find.text('Outlined'), findsOneWidget);
    expect(find.text('TextOnly'), findsOneWidget);
    expect(find.text('Elevated'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);

    await tester.tap(find.text('New'));
    await tester.pump();
    expect(fabClicks, 1);

    await tester.tap(find.text('Display'));
    await tester.pump();
    expect(navIndex, 1);

    await tester.tap(find.text('2'));
    await tester.pump();
    expect(page, 2);
  });

  testWidgets('Display, extended inputs, and overlay widgets render & update',
      (tester) async {
    var switchTile = false;
    var checkTile = true;
    var currentStep = 0;
    var quantity = 2;
    var rating = 4;
    var selectedColor = const Color(0xFF0088FF);
    var selectedDate = DateTime(2026, 12, 10);
    var tags = <String>['glass', 'ios26'];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GlassGroupedSection(
                      header: 'PREFERENCES',
                      children: [
                        const GlassAvatar(
                          initials: 'LG',
                          statusColor: Colors.green,
                        ),
                        const GlassDivider(),
                        GlassSwitchListTile(
                          title: const Text('Haptic Refraction'),
                          value: switchTile,
                          onChanged: (v) => setState(() => switchTile = v),
                        ),
                        const GlassDivider(),
                        GlassCheckboxListTile(
                          title: const Text('Enable Dispersion'),
                          value: checkTile,
                          onChanged: (v) => setState(() => checkTile = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        GlassChip(label: 'Selected', selected: true, onPressed: () {}),
                        const GlassStatCard(
                            label: 'FPS', value: '120', delta: '+4%'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const GlassTimeline(
                      items: [
                        GlassTimelineItem(
                          title: 'Shader Compiled',
                          subtitle: 'Impeller IPLR ready',
                          completed: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GlassStepper(
                      steps: const [
                        GlassStepData(title: 'Step One', content: Text('Body 1')),
                        GlassStepData(title: 'Step Two', content: Text('Body 2')),
                      ],
                      currentStep: currentStep,
                      onStepTapped: (i) => setState(() => currentStep = i),
                    ),
                    const SizedBox(height: 12),
                    const GlassDataTable(
                      columns: [
                        GlassDataColumn(label: 'Widget'),
                        GlassDataColumn(label: 'Layer', numeric: true),
                      ],
                      rows: [
                        [Text('GlassCard'), Text('SDF')],
                      ],
                    ),
                    const SizedBox(height: 12),
                    const GlassChart(
                      title: 'Frame Budget',
                      points: [
                        GlassChartPoint(label: 'Mon', value: 8),
                        GlassChartPoint(label: 'Tue', value: 12),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const GlassCarousel(
                      height: 100,
                      items: [
                        GlassCard(child: Text('Slide A')),
                        GlassCard(child: Text('Slide B')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const GlassEmptyState(
                      icon: Icon(Icons.inbox_rounded),
                      title: 'Zero Warnings',
                    ),
                    const SizedBox(height: 12),
                    GlassFormSection(
                      header: 'EXTENDED INPUTS',
                      children: [
                        const GlassTextArea(label: 'Notes', placeholder: 'Write...'),
                        const GlassPasswordField(label: 'Secret'),
                        GlassNumberInput(
                          label: 'Count',
                          value: quantity,
                          onChanged: (v) => setState(() => quantity = v),
                        ),
                        GlassOtpInput(length: 4, onCompleted: (_) {}),
                        GlassTagInput(
                          tags: tags,
                          onChanged: (t) => setState(() => tags = t),
                        ),
                        GlassRatingBar(
                          rating: rating,
                          onChanged: (r) => setState(() => rating = r),
                        ),
                        GlassColorPicker(
                          selectedColor: selectedColor,
                          onChanged: (c) => setState(() => selectedColor = c),
                        ),
                        GlassCalendarPicker(
                          selectedDate: selectedDate,
                          onChanged: (d) => setState(() => selectedDate = d),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const GlassProgressIndicator(value: 0.7),
                    const SizedBox(height: 8),
                    const GlassActivityIndicator(),
                    const SizedBox(height: 8),
                    const GlassBanner(content: Text('Connected cleanly')),
                    const SizedBox(height: 8),
                    GlassTooltip(
                      message: 'Refractive Hint',
                      child: GlassButton(
                        label: 'Open Sheet',
                        onPressed: () {
                          showGlassBottomSheet<void>(
                            context: context,
                            builder: (_) => const Padding(
                              padding: EdgeInsets.all(20),
                              child: Text('Sheet Body'),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Haptic Refraction'), findsOneWidget);
    expect(find.text('Shader Compiled'), findsOneWidget);
    expect(find.text('Frame Budget'), findsOneWidget);
    expect(find.text('Zero Warnings'), findsOneWidget);
    expect(find.text('Connected cleanly'), findsOneWidget);

    await tester.tap(find.text('Haptic Refraction'));
    await tester.pump();
    expect(switchTile, isTrue);

    await tester.ensureVisible(find.text('Open Sheet'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Open Sheet'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Sheet Body'), findsOneWidget);
  });

  testWidgets('GlassTheme, upgraded GlassScaffold, and complete UI/UX kit render',
      (tester) async {
    var expandedCalled = false;
    var dockTapped = false;
    var toggleSet = <String>{'shader'};
    var filterSet = <String>{'UI'};
    var dropCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: GlassTheme(
          data: GlassThemeData(
            lightTokens: GlassTokens.light.copyWith(accent: const Color(0xFFAF52DE)),
            defaultBlur: 6.0,
          ),
          child: GlassScaffold(
            persistentFooterButtons: [
              GlassTextButton(label: 'FooterBtn', onPressed: () {}),
            ],
            bottomSheet: const GlassBanner(content: Text('Persistent Notice')),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: StatefulBuilder(
                builder: (context, setState) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          GlassBadgeOverlay(
                            count: 12,
                            child: Icon(Icons.notifications_rounded),
                          ),
                          SizedBox(width: 12),
                          GlassStatusPill(
                            label: 'Online',
                            pulse: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const GlassCallout(
                        title: 'Shader Hint',
                        description: 'Supports Vulkan & Metal Impeller.',
                        tone: GlassStatusTone.info,
                      ),
                      const SizedBox(height: 10),
                      GlassExpansionTile(
                        title: const Text('Expandable Details'),
                        onExpansionChanged: (_) => expandedCalled = true,
                        children: const [Text('Expanded Content')],
                      ),
                      const SizedBox(height: 10),
                      GlassSwipeAction(
                        trailingActions: [
                          GlassSwipeActionItem(
                            icon: const Icon(Icons.archive_rounded),
                            label: 'Archive',
                            onPressed: () {},
                          ),
                        ],
                        child: const GlassCard(child: Text('Swipeable Item')),
                      ),
                      const SizedBox(height: 10),
                      const GlassAvatarGroup(
                        maxVisible: 2,
                        avatars: [
                          GlassAvatar(initials: 'AA'),
                          GlassAvatar(initials: 'BB'),
                          GlassAvatar(initials: 'CC'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const GlassCodeBlock(
                        code: 'GlassButton(label: "Hi", onPressed: () {})',
                      ),
                      const SizedBox(height: 10),
                      const GlassKeyValueList(
                        header: 'ENGINE',
                        items: [
                          GlassPropertyItem(label: 'Backend', value: 'Vulkan'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      GlassToggleButtons<String>(
                        options: const [
                          (value: 'shader', label: 'Shader', icon: null),
                          (value: 'spring', label: 'Spring', icon: null),
                        ],
                        selected: toggleSet,
                        onChanged: (next) => setState(() => toggleSet = next),
                      ),
                      const SizedBox(height: 10),
                      GlassFilterBar(
                        filters: const ['UI', 'Forms', 'Shaders'],
                        selected: filterSet,
                        onToggle: (f) => setState(() => filterSet = {f}),
                        onClear: () => setState(() => filterSet = {}),
                      ),
                      const SizedBox(height: 10),
                      GlassFloatingDock(
                        selectedIndex: 0,
                        items: [
                          GlassDockItem(
                            icon: const Icon(Icons.home_rounded),
                            label: 'Home',
                            onPressed: () => dockTapped = true,
                          ),
                          GlassDockItem(
                            icon: const Icon(Icons.settings_rounded),
                            label: 'Settings',
                            onPressed: () {},
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      GlassFileDropzone(
                        onPickPressed: () => setState(() => dropCount++),
                      ),
                      const SizedBox(height: 10),
                      const GlassImageCard(
                        media: ColoredBox(color: Color(0xFF0A84FF)),
                        title: 'Hero Card',
                        subtitle: 'Liquid caption',
                        badge: GlassBadge('4K'),
                      ),
                      const SizedBox(height: 10),
                      GlassPricingCard(
                        plan: 'Pro Kit',
                        price: r'$29',
                        badge: 'Popular',
                        highlighted: true,
                        features: const ['All 90+ components', 'GLSL Shaders'],
                        ctaLabel: 'Upgrade',
                        onSelected: () {},
                      ),
                      const SizedBox(height: 10),
                      const GlassSplitPane(
                        sidebar: GlassCard(child: Text('Sidebar')),
                        detail: GlassCard(child: Text('Detail Pane')),
                      ),
                      const SizedBox(height: 10),
                      GlassTimePickerRow(
                        time: const TimeOfDay(hour: 9, minute: 30),
                        onChanged: (_) {},
                      ),
                      const SizedBox(height: 10),
                      const GlassStepIndicator(currentStep: 2, totalSteps: 4),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('12'), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);
    expect(find.text('Shader Hint'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(find.text('Backend'), findsOneWidget);
    expect(find.text('Hero Card'), findsOneWidget);
    expect(find.text('Pro Kit'), findsOneWidget);
    expect(find.text('Detail Pane'), findsOneWidget);
    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(find.text('Persistent Notice'), findsOneWidget);
    expect(find.text('FooterBtn'), findsOneWidget);

    await tester.ensureVisible(find.text('Expandable Details'));
    await tester.tap(find.text('Expandable Details'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(expandedCalled, isTrue);

    await tester.ensureVisible(find.byIcon(Icons.home_rounded));
    await tester.tap(find.byIcon(Icons.home_rounded));
    expect(dockTapped, isTrue);

    await tester.ensureVisible(find.text('Drop files or tap to upload'));
    await tester.tap(find.text('Drop files or tap to upload'));
    expect(dropCount, 1);
  });
}
