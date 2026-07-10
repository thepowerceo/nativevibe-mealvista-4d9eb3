import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meal_mirror/gen_l10n/app_localizations.dart';
import 'package:meal_mirror/providers/auth_controller.dart';
import 'package:meal_mirror/providers/meal_provider.dart';
import 'package:meal_mirror/providers/profile_provider.dart';
import 'package:meal_mirror/widgets/home/add_meal_button.dart';
import 'package:meal_mirror/widgets/home/calorie_summary_card.dart';
import 'package:meal_mirror/widgets/home/todays_meals_list.dart';
import 'package:provider/provider.dart';

/// The main home screen of the CalorieCam application.
class HomeScreen extends StatefulWidget {
  /// Constructs a [HomeScreen].
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0; // For bottom navigation bar

  @override
  void initState() {
    super.initState();
    // Fetch initial data when the screen is first built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MealProvider>().fetchMealLogs();
      context.read<ProfileProvider>().fetchUserProfile();
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // ARCHITECTURE: GoRouter for navigation based on selected index.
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
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final AuthController authController = context.watch<AuthController>();

    // If not signed in, redirect to sign-in/sign-up screen.
    // FUTURE_WORK: Implement a proper authentication flow and screens.
    if (!authController.isSignedIn) {
      // TRADEOFF: For now, we'll just show a placeholder.
      // In a real app, this would navigate to a dedicated auth screen.
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(l10n.pleaseSignIn), // l10n: "Please sign in to use the app."
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => authController.signInAnonymously(), // Example: anonymous sign-in
                child: Text(l10n.signInAnonymously), // l10n: "Sign In Anonymously"
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName), // l10n: "CalorieCam"
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: l10n.signOut, // l10n: "Sign Out"
            onPressed: () async {
              await authController.signOut();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.signedOutSuccessfully)), // l10n: "Signed out successfully."
                );
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<MealProvider>().fetchMealLogs();
          await context.read<ProfileProvider>().fetchUserProfile();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(), // Always allow scroll for RefreshIndicator
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CalorieSummaryCard(
                targetCalories: context.watch<ProfileProvider>().userProfile?.targetCalories ?? 2000,
                consumedCalories: context.watch<MealProvider>().getTotalCaloriesForDate(DateTime.now()),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.todaysMeals, // l10n: "Today's Meals"
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              const TodaysMealsList(),
            ],
          ),
        ),
      ),
      floatingActionButton: const AddMealButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.home, // l10n: "Home"
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history),
            label: l10n.history, // l10n: "History"
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l10n.profile, // l10n: "Profile"
          ),
        ],
      ),
    );
  }
}