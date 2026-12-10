import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:biz_able_mobile/app/app_state.dart';
import 'package:biz_able_mobile/app/biz_able_app.dart';
import 'package:biz_able_mobile/app/floating_nav_bar.dart';
import 'package:biz_able_mobile/data/demo_business_repository.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final appState = AppState(repository: DemoBusinessRepository());
    await tester.pumpWidget(BizAbleApp(appState: appState));
  }

  Finder navLabel(String label) => find.descendant(
    of: find.byType(FloatingNavBar),
    matching: find.text(label),
  );

  // flutter_test's byTooltip looks for the framework Tooltip type, not the
  // material_ui one this app uses, so match the message directly.
  Finder navTooltip(String label) => find.byWidgetPredicate(
    (widget) => widget is Tooltip && widget.message == label,
  );

  testWidgets('Home shows the business overview', (WidgetTester tester) async {
    await pumpApp(tester, const Size(800, 600));

    expect(find.text('Overview of your business'), findsOneWidget);
    expect(find.text('Today at a glance'), findsOneWidget);
  });

  testWidgets('Phone width shows an icon-only navbar', (tester) async {
    await pumpApp(tester, const Size(390, 844));

    expect(navLabel('Transactions'), findsNothing);
    expect(navTooltip('Transactions'), findsOneWidget);
    expect(find.bySemanticsLabel('Profile'), findsOneWidget);

    await tester.tap(navTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Profile'), findsOneWidget);
  });

  testWidgets('Wide screens show navbar labels', (tester) async {
    await pumpApp(tester, const Size(900, 1000));

    expect(navLabel('Transactions'), findsOneWidget);
    expect(navLabel('Assistant'), findsOneWidget);
  });
}
