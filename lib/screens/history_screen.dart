import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:meal_mirror/gen_l10n/app_localizations.dart';
import 'package:meal_mirror/providers/meal_provider.dart';
import 'package:meal_mirror/models/meal_log.dart';
import 'package:meal_mirror/widgets/history/meal_history_card.dart';
import 'package:meal_mirror/widgets/history/date_header.dart';
import 'package:meal_mirror/widgets/history/history_empty_state.dart';
import 'package:meal_mirror/widgets/history/history_loading_skeleton.dart';
import 'package:intl/intl.dart'; // For date formatting

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;
    final mealProvider = context.watch<MealProvider>();
    final groupedMeals = mealProvider.mealsGroupedByDate;

    return Scaffold(
      appBar: AppBar(
        title: Text(appLocalizations.historyScreenTitle), // l10n: "Meal History"
        centerTitle: true,
      ),
      body: mealProvider.isLoading
          ? const HistoryLoadingSkeleton()
          : groupedMeals.isEmpty
              ? HistoryEmptyState(onAddMeal: () => context.go('/')) // Navigate to home to add meal
              : ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: groupedMeals.keys.length,
                  itemBuilder: (context, index) {
                    final date = groupedMeals.keys.elementAt(index);
                    final mealsForDate = groupedMeals[date]!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DateHeader(date: date),
                        const SizedBox(height: 8.0),
                        ...mealsForDate.map((meal) => Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: MealHistoryCard(meal: meal),
                            )),
                        if (index < groupedMeals.keys.length - 1)
                          const SizedBox(height: 16.0), // Space between dates
                      ],
                    );
                  },
                ),
    );
  }
}