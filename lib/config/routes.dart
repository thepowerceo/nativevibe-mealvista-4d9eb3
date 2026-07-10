import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:macro_muse/screens/home_screen.dart';
import 'package:macro_muse/screens/history_screen.dart';
import 'package:macro_muse/screens/profile_screen.dart';
import 'package:macro_muse/screens/photo_capture_screen.dart'; // New import
import 'package:macro_muse/screens/analysis_placeholder_screen.dart'; // New import
import 'package:macro_muse/gen_l10n/app_localizations.dart'; // For localized titles

// ARCHITECTURE: GoRouter for declarative navigation
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    ShellRoute(
      builder: (BuildContext context, GoRouterState state, Widget child) {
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
          path: '/history',
          builder: (BuildContext context, GoRouterState state) {
            return const HistoryScreen();
          },
        ),
        GoRoute(
          path: '/profile',
          builder: (BuildContext context, GoRouterState state) {
            return const ProfileScreen();
          },
        ),
      ],
    ),
    // USER_DECISION: Added dedicated routes for photo capture and analysis
    GoRoute(
      path: '/capture',
      builder: (context, state) => const PhotoCaptureScreen(),
    ),
    GoRoute(
      path: '/analysis',
      builder: (context, state) {
        final String? imagePath = state.extra as String?;
        if (imagePath == null) {
          // TRADEOFF: Simple error handling for missing image path, could be a dedicated error screen
          return Scaffold(
            appBar: AppBar(title: Text(AppLocalizations.of(context)!.errorTitle)), // l10n: "Error"
            body: Center(child: Text(AppLocalizations.of(context)!.analysisImagePathMissing)), // l10n: "Image path missing for analysis."
          );
        }
        return AnalysisPlaceholderScreen(imagePath: imagePath);
      },
    ),
  ],
);

// ARCHITECTURE: Scaffold with Bottom Navigation Bar for top-level routes
class _ScaffoldWithNavBar extends StatefulWidget {
  const _ScaffoldWithNavBar({required this.child});
  final Widget child;

  @override
  State<_ScaffoldWithNavBar> createState() => _ScaffoldWithNavBarState();
}

class _ScaffoldWithNavBarState extends State<_ScaffoldWithNavBar> {
  int _currentIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/history');
        break;
      case 2:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onItemTapped,
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: localizations.navHome, // l10n: "Home"
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history),
            label: localizations.navHistory, // l10n: "History"
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: localizations.navProfile, // l10n: "Profile"
          ),
        ],
      ),
    );
  }
}