import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:meal_mirror/gen_l10n/app_localizations.dart';
import 'package:meal_mirror/providers/meal_provider.dart';
import 'package:intl/intl.dart'; // For date formatting
import 'package:meal_mirror/widgets/history/meal_history_card.dart'; // Reusing meal card

class NutritionDashboardScreen extends StatefulWidget {
  const NutritionDashboardScreen({super.key});

  @override
  State<NutritionDashboardScreen> createState() => _NutritionDashboardScreenState();
}

class _NutritionDashboardScreenState extends State<NutritionDashboardScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;
    final mealProvider = context.watch<MealProvider>();
    final dailySummary = mealProvider.getDailyNutritionSummary(_selectedDate);

    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(appLocalizations.dashboardScreenTitle), // l10n: "Nutrition Dashboard"
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Selector
            _buildDateSelector(context, appLocalizations),
            const SizedBox(height: 24.0),

            // Total Calories Card
            _buildSummaryCard(
              context,
              appLocalizations.totalCaloriesLabel, // l10n: "Total Calories"
              '${dailySummary['calories']?.toStringAsFixed(0) ?? '0'} kcal',
              Icons.local_fire_department,
              colorScheme.primaryContainer,
            ),
            const SizedBox(height: 16.0),

            // Macronutrients Summary
            Text(
              appLocalizations.macronutrientsLabel, // l10n: "Macronutrients"
              style: textTheme.titleLarge?.copyWith(color: colorScheme.onSurface),
            ),
            const SizedBox(height: 12.0),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12.0,
              mainAxisSpacing: 12.0,
              childAspectRatio: 1.8,
              children: [
                _buildMacroCard(
                  context,
                  appLocalizations.proteinLabel, // l10n: "Protein"
                  '${dailySummary['protein']?.toStringAsFixed(1) ?? '0.0'}g',
                  colorScheme.secondaryContainer,
                ),
                _buildMacroCard(
                  context,
                  appLocalizations.carbsLabel, // l10n: "Carbs"
                  '${dailySummary['carbs']?.toStringAsFixed(1) ?? '0.0'}g',
                  colorScheme.tertiaryContainer,
                ),
                _buildMacroCard(
                  context,
                  appLocalizations.fatLabel, // l10n: "Fat"
                  '${dailySummary['fat']?.toStringAsFixed(1) ?? '0.0'}g',
                  colorScheme.errorContainer,
                ),
              ],
            ),
            const SizedBox(height: 24.0),

            // Could add a list of meals for the day here if desired
            Text(
              appLocalizations.mealsForDayLabel, // l10n: "Meals for this day"
              style: textTheme.titleLarge?.copyWith(color: colorScheme.onSurface),
            ),
            const SizedBox(height: 12.0),
            mealProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : (mealProvider.mealsGroupedByDate[DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day)]?.isEmpty ?? true)
                    ? Center(child: Text(appLocalizations.noMealsLoggedForDay)) // l10n: "No meals logged for this day."
                    : Column(
                        children: mealProvider.mealsGroupedByDate[DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day)]!
                            .map((meal) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12.0),
                                  child: MealHistoryCard(meal: meal),
                                ))
                            .toList(),
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context, AppLocalizations appLocalizations) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            setState(() {
              _selectedDate = _selectedDate.subtract(const Duration(days: 1));
            });
          },
        ),
        GestureDetector(
          onTap: () async {
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: _selectedDate,
              firstDate: DateTime(2000),
              lastDate: DateTime.now(),
            );
            if (picked != null && picked != _selectedDate) {
              setState(() {
                _selectedDate = picked;
              });
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Text(
              DateFormat.yMMMd().format(_selectedDate),
              style: textTheme.titleMedium?.copyWith(color: colorScheme.onSurface),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.arrow_forward_ios),
          onPressed: () {
            if (_selectedDate.isBefore(DateTime.now().subtract(const Duration(days: 0)))) { // Prevent going past today
              setState(() {
                _selectedDate = _selectedDate.add(const Duration(days: 1));
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
      BuildContext context, String title, String value, IconData icon, Color color) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: color,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, size: 40, color: colorScheme.onPrimaryContainer),
            const SizedBox(width: 16.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.labelLarge?.copyWith(color: colorScheme.onPrimaryContainer),
                  ),
                  Text(
                    value,
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroCard(
      BuildContext context, String title, String value, Color color) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: color,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: textTheme.labelLarge?.copyWith(color: colorScheme.onSecondaryContainer),
            ),
            Text(
              value,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSecondaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}