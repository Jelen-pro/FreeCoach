import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/domain/auth_repository.dart';
import '../features/auth/presentation/code_screen.dart';
import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/dashboard/presentation/home_screen.dart';
import '../features/nutrition/domain/food_catalog.dart';
import '../features/nutrition/domain/food_log.dart';
import '../features/nutrition/presentation/nutrition_screen.dart';
import '../features/onboarding/domain/profile_repository.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/profile_loading_screen.dart';
import '../shared/widgets/coming_soon_screen.dart';

const _sections = [
  (path: '/', label: 'Home', icon: Icons.home_outlined),
  (path: '/workout', label: 'Workout', icon: Icons.fitness_center),
  (path: '/nutrition', label: 'Nutrition', icon: Icons.restaurant_outlined),
  (path: '/progress', label: 'Progress', icon: Icons.show_chart),
  (path: '/community', label: 'Community', icon: Icons.group_outlined),
];

const _publicPaths = {'/signin', '/forgot', '/verify'};

GoRouter createRouter({
  required AuthRepository auth,
  required ProfileRepository profiles,
  required FoodLogRepository foodLog,
  required FoodCatalog catalog,
}) => GoRouter(
  refreshListenable: Listenable.merge([auth, profiles]),
  redirect: (context, state) {
    final loc = state.matchedLocation;
    if (!auth.signedIn) return _publicPaths.contains(loc) ? null : '/signin';

    // Signed in: wait for the profile, then onboard or open the app.
    if (profiles.status != ProfileStatus.ready) {
      return loc == '/loading' ? null : '/loading';
    }
    if (profiles.profile == null) {
      return loc == '/onboarding' ? null : '/onboarding';
    }
    final inApp =
        !_publicPaths.contains(loc) && loc != '/loading' && loc != '/onboarding';
    return inApp ? null : '/';
  },
  routes: [
    GoRoute(path: '/signin', builder: (_, _) => SignInScreen(auth: auth)),
    GoRoute(
      path: '/forgot',
      builder: (_, _) => ForgotPasswordScreen(auth: auth),
    ),
    GoRoute(
      path: '/verify',
      // The code screen can't be restored without the email it was sent to.
      redirect: (_, state) => state.extra is CodeArgs ? null : '/signin',
      builder: (_, state) =>
          CodeScreen(auth: auth, args: state.extra! as CodeArgs),
    ),
    GoRoute(
      path: '/loading',
      builder: (_, _) => ProfileLoadingScreen(auth: auth, profiles: profiles),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (_, _) => OnboardingScreen(profiles: profiles),
    ),
    // Each tab keeps its own navigation history.
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            for (final s in _sections)
              NavigationDestination(icon: Icon(s.icon), label: s.label),
          ],
        ),
      ),
      branches: [
        for (final s in _sections)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: s.path,
                builder: (context, state) => switch (s.path) {
                  '/' => ListenableBuilder(
                    listenable: Listenable.merge([profiles, foodLog]),
                    // The profile is cleared on sign-out a moment before the
                    // router leaves this screen.
                    builder: (context, _) => profiles.profile == null
                        ? const SizedBox.shrink()
                        : HomeScreen(
                            profile: profiles.profile!,
                            log: foodLog,
                            // Temporary home for sign out until the profile
                            // menu exists.
                            actions: [
                              IconButton(
                                tooltip: 'Sign out',
                                icon: const Icon(Icons.logout),
                                onPressed: auth.signOut,
                              ),
                            ],
                          ),
                  ),
                  '/nutrition' => ListenableBuilder(
                    listenable: profiles,
                    builder: (context, _) => profiles.profile == null
                        ? const SizedBox.shrink()
                        : NutritionScreen(
                            profile: profiles.profile!,
                            catalog: catalog,
                            log: foodLog,
                          ),
                  ),
                  _ => ComingSoonScreen(title: s.label, icon: s.icon),
                },
              ),
            ],
          ),
      ],
    ),
  ],
);
