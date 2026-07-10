import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meal_vista/gen_l10n/app_localizations.dart';
import 'package:meal_vista/screens/home_screen.dart';
import 'package:meal_vista/screens/camera_screen.dart';
import 'package:meal_vista/screens/manual_meal_entry_screen.dart';
import 'package:meal_vista/screens/history_screen.dart'; // New import
import 'package:meal_vista/screens/nutrition_dashboard_screen.dart'; // New import
import 'package:meal_vista/screens/profile_screen.dart'; // Assuming profile screen exists

// ARCHITECTURE: GoRouter configuration for app navigation.
final GoRouter appRouter = GoRouter(
  initialLocation: '/', // USER_DECISION: Start at the home screen
  routes: <RouteBase>[
    ShellRoute(
      builder: (BuildContext context, GoRouterState state, Widget child) {
        // USER_DECISION: Use a BottomNavigationBar for main navigation.
        return _ScaffoldWithNavBar(child: child);
      },
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, GoRouterState state) {
            return const HomeScreen();
          },
        ),
        GoRoute(
          path: '/history', // New route
          builder: (BuildContext context, GoRouterState state) {
            return const HistoryScreen();
          },
        ),
        GoRoute(
          path: '/dashboard', // New route
          builder: (BuildContext context, GoRouterState state) {
            return const NutritionDashboardScreen();
          },
        ),
        GoRoute(
          path: '/profile', // Assuming profile screen exists
          builder: (BuildContext context, GoRouterState state) {
            return const ProfileScreen();
          },
        ),
      ],
    ),
    // Routes without bottom navigation bar
    GoRoute(
      path: '/camera',
      builder: (BuildContext context, GoRouterState state) {
        return const CameraScreen();
      },
    ),
    GoRoute(
      path: '/manual_meal_entry',
      builder: (BuildContext context, GoRouterState state) {
        return const ManualMealEntryScreen();
      },
    ),
  ],
);

// ARCHITECTURE: Helper widget for Scaffold with BottomNavigationBar.
class _ScaffoldWithNavBar extends StatelessWidget {
  const _ScaffoldWithNavBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: (int index) => _onItemTapped(index, context),
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: appLocalizations.homeTabLabel, // l10n: "Home"
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history),
            label: appLocalizations.historyTabLabel, // l10n: "History"
          ),
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: appLocalizations.dashboardTabLabel, // l10n: "Dashboard"
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: appLocalizations.profileTabLabel, // l10n: "Profile"
          ),
        ],
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location == '/') {
      return 0;
    }
    if (location.startsWith('/history')) {
      return 1;
    }
    if (location.startsWith('/dashboard')) {
      return 2;
    }
    if (location.startsWith('/profile')) {
      return 3;
    }
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/history');
        break;
      case 2:
        context.go('/dashboard');
        break;
      case 3:
        context.go('/profile');
        break;
    }
  }
}