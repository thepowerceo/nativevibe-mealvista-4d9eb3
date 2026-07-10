import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/screens/analysis_screen.dart';
import 'package:macro_muse/screens/history_screen.dart';
import 'package:macro_muse/screens/home_screen.dart';
import 'package:macro_muse/screens/manual_meal_entry_screen.dart';
import 'package:macro_muse/screens/meal_capture_screen.dart';
import 'package:macro_muse/screens/profile_screen.dart';

// ARCHITECTURE: GoRouter for declarative navigation
final GoRouter appRouter = GoRouter(
  initialLocation: '/home',
  routes: <RouteBase>[
    ShellRoute(
      builder: (BuildContext context, GoRouterState state, Widget child) {
        return _ScaffoldWithNavBar(child: child);
      },
      routes: <RouteBase>[
        GoRoute(
          path: '/home',
          builder: (BuildContext context, GoRouterState state) {
            return const HomeScreen();
          }),
        GoRoute(
          path: '/history',
          builder: (BuildContext context, GoRouterState state) {
            return const HistoryScreen();
          }),
        GoRoute(
          path: '/profile',
          builder: (BuildContext context, GoRouterState state) {
            return const ProfileScreen();
          }),
      ]),
    GoRoute(
      path: '/capture',
      builder: (BuildContext context, GoRouterState state) {
        return const MealCaptureScreen();
      }),
    GoRoute(
      path: '/analysis',
      builder: (BuildContext context, GoRouterState state) {
        final String imagePath = state.extra as String;
        return AnalysisScreen(imagePath: imagePath);
      }),
    GoRoute(
      path: '/manual-entry',
      builder: (BuildContext context, GoRouterState state) {
        return const ManualMealEntryScreen();
      }),
  ]);

class _ScaffoldWithNavBar extends StatelessWidget {
  const _ScaffoldWithNavBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: (int index) => _onItemTapped(index, context),
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: localizations.homeTab, // l10n: "Home"
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_toggle_off_outlined),
            selectedIcon: const Icon(Icons.history),
            label: localizations.historyTab, // l10n: "History"
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: localizations.profileTab, // l10n: "Profile"
          ),
        ]));
  }

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/home')) {
      return 0;
    }
    if (location.startsWith('/history')) {
      return 1;
    }
    if (location.startsWith('/profile')) {
      return 2;
    }
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        GoRouter.of(context).go('/home');
        break;
      case 1:
        GoRouter.of(context).go('/history');
        break;
      case 2:
        GoRouter.of(context).go('/profile');
        break;
    }
  }
}