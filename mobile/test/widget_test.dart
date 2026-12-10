import 'package:flutter_test/flutter_test.dart';

import 'package:biz_able_mobile/app/app_state.dart';
import 'package:biz_able_mobile/app/biz_able_app.dart';
import 'package:biz_able_mobile/data/demo_business_repository.dart';

void main() {
  testWidgets('Home shows the business overview', (WidgetTester tester) async {
    final appState = AppState(repository: DemoBusinessRepository());
    await tester.pumpWidget(BizAbleApp(appState: appState));

    expect(find.text('Overview of your business'), findsOneWidget);
    expect(find.text('Today at a glance'), findsOneWidget);
  });
}
