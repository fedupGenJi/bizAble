import 'package:material_ui/material_ui.dart';

import '../../app/app_state.dart';
import '../../app/biz_able_theme.dart';

class AccessibilitySettingsScreen extends StatelessWidget {
  const AccessibilitySettingsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        BizAbleSpacing.page,
        BizAbleSpacing.page,
        BizAbleSpacing.page,
        BizAbleSpacing.page * 2 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Text(
          'Make BizAble easier to use',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: BizAbleSpacing.unit),
        Text(
          'These preferences apply during this demo session. Your device’s accessibility settings continue to work too.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: BizAbleSpacing.page),
        _SettingsSection(
          title: 'Display and motion',
          children: [
            Semantics(
              label: 'App text size, ${_sizeName(appState.textScale)}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.text_fields),
                      const SizedBox(width: BizAbleSpacing.unit * 1.5),
                      Expanded(
                        child: Text(
                          'Text size: ${_sizeName(appState.textScale)}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: appState.textScale,
                    min: 1.0,
                    max: 1.3,
                    divisions: 2,
                    label: _sizeName(appState.textScale),
                    onChanged: appState.setTextScale,
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 40),
                    child: Text(
                      'Larger text also follows your device setting.',
                    ),
                  ),
                ],
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.contrast),
              title: const Text('Higher contrast'),
              subtitle: const Text(
                'Use stronger text, borders, and focus outlines.',
              ),
              value: appState.highContrast,
              onChanged: appState.setHighContrast,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.motion_photos_off_outlined),
              title: const Text('Reduce motion'),
              subtitle: const Text(
                'Ask animated parts of the app to minimize movement.',
              ),
              value: appState.reduceMotion,
              onChanged: appState.setReduceMotion,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: appState.resetAccessibilityPreferences,
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset accessibility settings'),
              ),
            ),
          ],
        ),
        const SizedBox(height: BizAbleSpacing.page),
        _SettingsSection(
          title: 'Quick guide',
          children: const [
            _GuideStep(
              number: '1',
              title: 'Check today’s overview',
              detail: 'Home shows today’s sales, expenses, and net amount.',
            ),
            _GuideStep(
              number: '2',
              title: 'Record a sale or expense',
              detail: 'Open Assistant and type a demo phrase or enter details manually.',
            ),
            _GuideStep(
              number: '3',
              title: 'Review before saving',
              detail:
                  'Correct the amount and description, then confirm the entry.',
            ),
            _GuideStep(
              number: '4',
              title: 'Find records and trends',
              detail:
                  'Search Transactions or open Business insights from Home.',
            ),
          ],
        ),
        const SizedBox(height: BizAbleSpacing.page),
        Container(
          padding: const EdgeInsets.all(BizAbleSpacing.unit * 1.5),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
          ),
          child: const Text(
            'This prototype uses sample data stored in memory. Voice input, Nepali translations, and backend services are not connected. Records and accessibility choices reset when you restart the app.',
          ),
        ),
      ],
    );
  }

  static String _sizeName(double value) {
    if (value < 1.1) return 'Standard';
    if (value < 1.25) return 'Large';
    return 'Largest';
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  // A Material (not a coloured Container) so the switch tiles' ink ripples
  // paint on this card instead of being hidden behind it.
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
      side: BorderSide(color: Theme.of(context).colorScheme.outline),
    ),
    child: Padding(
      padding: const EdgeInsets.all(BizAbleSpacing.unit * 1.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: BizAbleSpacing.unit),
          ...children,
        ],
      ),
    ),
  );
}

class _GuideStep extends StatelessWidget {
  const _GuideStep({
    required this.number,
    required this.title,
    required this.detail,
  });

  final String number;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: BizAbleSpacing.unit),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 15,
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          child: Text(number),
        ),
        const SizedBox(width: BizAbleSpacing.unit * 1.5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              Text(detail),
            ],
          ),
        ),
      ],
    ),
  );
}
