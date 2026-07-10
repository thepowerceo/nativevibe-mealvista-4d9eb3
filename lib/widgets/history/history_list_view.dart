import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:collection/collection.dart';
import 'package:meal_mirror/models/meal_log.dart';
import 'package:meal_mirror/providers/meal_provider.dart';
import 'package:meal_mirror/widgets/history/date_header.dart';
import 'package:meal_mirror/widgets/history/meal_history_card.dart';
import 'package:meal_mirror/gen_l10n/app_localizations.dart';

class HistoryListView extends StatelessWidget {
  final List<MealLog> meals;

  const HistoryListView({super.key, required this.meals});

  @override
  Widget build(BuildContext context) {
    // ARCHITECTURE: Group meals by day for a structured history view.
    final Map<DateTime, List<MealLog>> groupedMeals = groupBy(
      meals,
      (MealLog meal) => DateTime(meal.createdAt.year, meal.createdAt.month, meal.createdAt.day),
    );

    final List<DateTime> sortedKeys = groupedMeals.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 32),
      itemCount: sortedKeys.length,
      itemBuilder: (BuildContext context, int index) {
        final DateTime date = sortedKeys[index];
        final List<MealLog> mealsForDay = groupedMeals[date]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            DateHeader(date: date),
            ...mealsForDay.map((MealLog meal) => _buildDismissibleCard(context, meal)),
          ],
        );
      },
    );
  }

  Widget _buildDismissibleCard(BuildContext context, MealLog meal) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context)!;
    final MealProvider mealProvider = context.read<MealProvider>();

    return Dismissible(
      key: ValueKey(meal.id),
      direction: DismissDirection.endToStart,
      onDismissed: (DismissDirection direction) {
        mealProvider.deleteMealLog(meal.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(appLocalizations.mealDeletedSnackbar(meal.mealName)), // l10n: "'{mealName}' deleted."
          ),
        );
      },
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Icon(
          Icons.delete_outline,
          color: Theme.of(context).colorScheme.onErrorContainer,
          semanticLabel: 'Delete',
        ),
      ),
      child: MealHistoryCard(meal: meal),
    );
  }
}