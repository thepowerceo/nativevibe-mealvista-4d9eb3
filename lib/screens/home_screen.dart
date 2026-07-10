import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/providers/meal_provider.dart';
import 'package:macro_muse/providers/profile_provider.dart';
import 'package:macro_muse/widgets/home/daily_summary_card.dart';
import 'package:macro_muse/widgets/home/home_empty_state.dart';
import 'package:macro_muse/widgets/home/home_loading_skeleton.dart';
import 'package:macro_muse/widgets/home/meal_list_item.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // ARCHITECTURE: Fetch meals and profile on init to ensure data is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MealProvider>().fetchMealsForToday();
      context.read<ProfileProvider>().fetchUserProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final mealProvider = context.watch<MealProvider>();
    final profileProvider = context.watch<ProfileProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.homeTab), // l10n: "Home"
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await mealProvider.fetchMealsForToday();
          await profileProvider.fetchUserProfile();
        },
        child: Builder(
          builder: (context) {
            if (mealProvider.isLoading || profileProvider.isLoading) {
              return const HomeLoadingSkeleton();
            }
            if (mealProvider.error != null) {
              return Center(child: Text('Error: ${mealProvider.error}'));
            }
            if (profileProvider.error != null) {
              return Center(child: Text('Error: ${profileProvider.error}'));
            }

            final meals = mealProvider.todayMeals;
            final userProfile = profileProvider.userProfile;

            if (meals.isEmpty) {
              return const HomeEmptyState();
            }

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: DailySummaryCard(
                      dailyGoal: userProfile?.dailyCalorieGoal ?? 2000,
                      currentCalories: meals.fold<double>(0.0, (sum, meal) => sum + (meal.estimatedCalories ?? 0))))),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  sliver: SliverList.separated(
                    itemCount: meals.length,
                    itemBuilder: (context, index) {
                      final meal = meals[index];
                      return MealListItem(
                        mealEntry: meal,
                        onTap: () {
                          // USER_DECISION: Navigate to analysis screen for meal details
                          context.push('/analysis', extra: meal.id);
                        });
                    },
                    separatorBuilder: (context, index) => const SizedBox(height: 12.0))),
              ]);
          })),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/capture'),
        child: const Icon(Icons.camera_alt)));
  }
}