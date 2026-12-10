import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'biz_able_theme.dart';
import 'main_shell.dart';

class BizAbleApp extends StatelessWidget {
  const BizAbleApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) => MaterialApp(
        title: 'BizAble',
        debugShowCheckedModeBanner: false,
        theme: BizAbleTheme.light(highContrast: appState.highContrast),
        builder: (context, child) {
          final media = MediaQuery.of(context);
          final systemScale = media.textScaler.scale(1);
          return MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(systemScale * appState.textScale),
              disableAnimations:
                  media.disableAnimations || appState.reduceMotion,
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: MainShell(appState: appState),
      ),
    );
  }
}
