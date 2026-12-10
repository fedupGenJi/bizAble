import 'package:flutter/material.dart';

import 'app_state.dart';
import 'biz_able_theme.dart';
import 'main_shell.dart';

class BizAbleApp extends StatelessWidget {
  const BizAbleApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BizAble',
      debugShowCheckedModeBanner: false,
      theme: BizAbleTheme.light(),
      home: MainShell(appState: appState),
    );
  }
}
