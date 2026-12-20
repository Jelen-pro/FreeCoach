import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../shared/widgets/coming_soon_screen.dart';

const _sections = [
  (path: '/', label: 'Home', icon: Icons.home_outlined),
  (path: '/workout', label: 'Workout', icon: Icons.fitness_center),
  (path: '/nutrition', label: 'Nutrition', icon: Icons.restaurant_outlined),
  (path: '/progress', label: 'Progress', icon: Icons.show_chart),
  (path: '/community', label: 'Community', icon: Icons.group_outlined),
];

final router = GoRouter(
  routes: [
    // Each tab keeps its own navigation history.
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) => shell.goBranch(
            i,
            initialLocation: i == shell.currentIndex,
          ),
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
                builder: (context, state) =>
                    ComingSoonScreen(title: s.label, icon: s.icon),
              ),
            ],
          ),
      ],
    ),
  ],
);
