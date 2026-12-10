import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'floating_nav_bar.dart';
import '../features/assistant/assistant_entry_screen.dart';
import 'placeholder_tab.dart';
import '../features/home/home_dashboard.dart';
import '../features/transactions/transactions_screen.dart';
import '../features/settings/accessibility_settings_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.appState});

  final AppState appState;

  static const _destinations = <FloatingNavItem>[
    FloatingNavItem('Home', Icons.home_outlined, Icons.home),
    FloatingNavItem(
      'Transactions',
      Icons.receipt_long_outlined,
      Icons.receipt_long,
    ),
    FloatingNavItem('Inventory', Icons.inventory_2_outlined, Icons.inventory_2),
    FloatingNavItem('Assistant', Icons.mic_none, Icons.mic),
    FloatingNavItem('Profile', Icons.person_outline, Icons.person),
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
          // Content scrolls behind the floating bar; tab screens pad their
          // lists by MediaQuery padding so nothing ends up hidden under it.
          extendBody: true,
          bottomNavigationBar: FloatingNavBar(
            items: _destinations,
            selectedIndex: appState.selectedTab,
            onSelected: appState.selectTab,
            highContrast: appState.highContrast,
          ),
        );
      },
    );
  }
}
