import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/providers/meal_provider.dart';
import 'package:macro_muse/providers/profile_provider.dart';
import 'package:macro_muse/widgets/home/daily_summary_card.dart';
import 'package:macro_muse/widgets/home/todays_meals_list.dart';
import 'package:macro_muse/widgets/home/home_loading_skeleton.dart';
import 'package:macro_muse/widgets/home/home_empty_state.dart';
import 'package:macro_muse/models/meal.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // USER_DECISION: Fetch meals and profile on init for initial display
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MealProvider>().fetchTodaysMeals();
      context.read<ProfileProvider>()._initializeProfile(); // Directly call private method for initial fetch
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final mealProvider = context.watch<MealProvider>();
    final profileProvider = context.watch<ProfileProvider>();

    final isLoading = mealProvider.isLoading || profileProvider.isLoading;
    final hasError = mealProvider.error != null || profileProvider.error != null;
    final isEmpty = !isLoading && !hasError && mealProvider.todaysMeals.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.homeScreenTitle), // l10n: Today's Meals
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.go('/settings'),
            tooltip: localizations.settingsScreenTitle, // l10n: Settings
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await mealProvider.fetchTodaysMeals();
          await profileProvider._initializeProfile();
        },
        child: isLoading
            ? const HomeLoadingSkeleton()
            : hasError
                ? Center(child: Text(mealProvider.error ?? profileProvider.error ?? localizations.homeGenericError)) // l10n: An error occurred.
                : isEmpty
                    ? const HomeEmptyState()
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DailySummaryCard(
                              dailyCalorieGoal: profileProvider.userProfile?.dailyCalorieGoal ?? 2000,
                              todaysMeals: mealProvider.todaysMeals,
                            ),
                            const SizedBox(height: 24),
                            Text(
                              localizations.homeTodaysMeals, // l10n: Today's Meals
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),
                            TodaysMealsList(
                              meals: mealProvider.todaysMeals,
                              isLoading: mealProvider.isLoading,
                              error: mealProvider.error,
                            ),
                          ],
                        ),
                      ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/camera'),
        label: Text(localizations.homeAddMeal), // l10n: Add Meal
        icon: const Icon(Icons.camera_alt),
        tooltip: localizations.homeAddMealTooltip, // l10n: Add a new meal by taking a photo
      ),
    );
  }
}