import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/providers/meal_provider.dart';
import 'package:macro_muse/providers/profile_provider.dart';
import 'package:macro_muse/widgets/home/add_meal_button.dart';
import 'package:macro_muse/widgets/home/daily_summary_card.dart';
import 'package:macro_muse/widgets/home/home_empty_state.dart';
import 'package:macro_muse/widgets/home/home_loading_skeleton.dart';
import 'package:macro_muse/widgets/home/todays_meals_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // ARCHITECTURE: Fetch initial data for home screen
      context.read<ProfileProvider>().fetchUserProfile();
      context.read<MealProvider>().fetchTodaysMeals();
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final profileProvider = context.watch<ProfileProvider>();
    final mealProvider = context.watch<MealProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.homeTitle), // l10n: "Today's Meals"
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              profileProvider.fetchUserProfile();
              mealProvider.fetchTodaysMeals();
            },
            tooltip: localizations.refreshData, // l10n: "Refresh data"
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await profileProvider.fetchUserProfile();
          await mealProvider.fetchTodaysMeals();
        },
        child: Builder(
          builder: (context) {
            if (profileProvider.isLoading || mealProvider.isLoading) {
              return const HomeLoadingSkeleton();
            }
            if (profileProvider.errorMessage != null || mealProvider.errorMessage != null) {
              return Center(
                child: Text(
                  profileProvider.errorMessage ?? mealProvider.errorMessage ?? localizations.errorGeneric, // l10n: "An unexpected error occurred."
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                ),
              );
            }
            if (mealProvider.todaysMeals.isEmpty) {
              return const HomeEmptyState();
            }
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DailySummaryCard(
                    userProfile: profileProvider.userProfile,
                    dailyMeals: mealProvider.todaysMeals,
                  ),
                  const SizedBox(height: 32),
                  Text(
                    localizations.homeTodaysLog, // l10n: "Today's Log"
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  TodaysMealsList(
                    meals: mealProvider.todaysMeals,
                    isLoading: mealProvider.isLoading,
                    error: mealProvider.errorMessage,
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: AddMealButton(
        onTap: () => context.go('/capture'), // USER_DECISION: Navigate to photo capture screen
      ),
    );
  }
}