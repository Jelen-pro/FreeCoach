import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'router.dart';

class FreeCoachApp extends StatelessWidget {
  const FreeCoachApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'FreeCoach',
    theme: appTheme,
    routerConfig: router,
  );
}
