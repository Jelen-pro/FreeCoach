import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/auth/domain/auth_repository.dart';
import '../features/nutrition/domain/food_catalog.dart';
import '../features/nutrition/domain/food_log.dart';
import '../features/onboarding/domain/profile_repository.dart';
import 'router.dart';

class FreeCoachApp extends StatefulWidget {
  const FreeCoachApp({
    super.key,
    required this.auth,
    required this.profiles,
    required this.foodLog,
    required this.catalog,
  });
  final AuthRepository auth;
  final ProfileRepository profiles;
  final FoodLogRepository foodLog;
  final FoodCatalog catalog;

  @override
  State<FreeCoachApp> createState() => _FreeCoachAppState();
}

class _FreeCoachAppState extends State<FreeCoachApp>
    with WidgetsBindingObserver {
  late final GoRouter _router = createRouter(
    auth: widget.auth,
    profiles: widget.profiles,
    foodLog: widget.foodLog,
    catalog: widget.catalog,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.auth.addListener(_syncProfile);
    widget.profiles.addListener(_syncFoodLog);
    _syncProfile();
    _syncFoodLog();
  }

  // Load the profile after sign-in; forget it after sign-out.
  void _syncProfile() {
    if (!widget.auth.signedIn) {
      if (widget.profiles.status != ProfileStatus.idle) widget.profiles.clear();
    } else if (widget.profiles.status == ProfileStatus.idle) {
      widget.profiles.load();
    }
  }

  // Today's food log exists only for users who have finished onboarding.
  void _syncFoodLog() {
    if (widget.profiles.profile == null) {
      if (widget.foodLog.status != LogStatus.idle) widget.foodLog.clear();
    } else if (widget.foodLog.status == LogStatus.idle) {
      widget.foodLog.load();
    }
  }

  // The app can stay open past midnight; start the new day's log.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) widget.foodLog.refreshIfNewDay();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.auth.removeListener(_syncProfile);
    widget.profiles.removeListener(_syncFoodLog);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'FreeCoach',
    theme: appTheme,
    routerConfig: _router,
  );
}
