import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import '../features/assistant/assistant_entry_screen.dart';
import 'placeholder_tab.dart';
import '../features/home/home_dashboard.dart';
import '../features/transactions/transactions_screen.dart';
import '../features/settings/accessibility_settings_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.appState});

  final AppState appState;

  static const _destinations = <_AppDestination>[
    _AppDestination('Home', Icons.home_outlined, Icons.home),
    _AppDestination(
      'Transactions',
      Icons.receipt_long_outlined,
      Icons.receipt_long,
    ),
    _AppDestination('Inventory', Icons.inventory_2_outlined, Icons.inventory_2),
    _AppDestination('Assistant', Icons.mic_none, Icons.mic),
    _AppDestination('Profile', Icons.person_outline, Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final destination = _destinations[appState.selectedTab];
        return Scaffold(
          appBar: AppBar(title: Text(destination.label)),
          body: switch (appState.selectedTab) {
            0 => HomeDashboard(appState: appState),
            1 => TransactionsScreen(appState: appState),
            3 => AssistantEntryScreen(appState: appState),
            4 => AccessibilitySettingsScreen(appState: appState),
            _ => PlaceholderTab(
              icon: destination.selectedIcon,
              title: destination.label,
            ),
          },
          bottomNavigationBar: NavigationBar(
            selectedIndex: appState.selectedTab,
            onDestinationSelected: appState.selectTab,
            destinations: [
              for (final item in _destinations)
                NavigationDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.selectedIcon),
                  label: item.label,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _AppDestination {
  const _AppDestination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
