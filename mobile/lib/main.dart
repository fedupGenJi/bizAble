import 'package:flutter/material.dart';

import 'app/app_state.dart';
import 'app/biz_able_app.dart';
import 'data/demo_business_repository.dart';

void main() {
  runApp(BizAbleApp(appState: AppState(repository: DemoBusinessRepository())));
}
