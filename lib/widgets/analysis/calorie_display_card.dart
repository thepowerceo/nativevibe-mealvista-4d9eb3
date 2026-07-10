import 'package:flutter/material.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';

class CalorieDisplayCard extends StatelessWidget {
  final int calories;

  const CalorieDisplayCard({super.key, required this.calories});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final localizations = AppLocalizations.of(context)!;

    return Card(
      elevation: 4,
      shadowColor: colorScheme.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              colorScheme.primary.withOpacity(0.8),
              colorScheme.primary,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Text(
              calories.toString(),
              style: textTheme.displayMedium?.copyWith(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              localizations.analysisEstimatedCaloriesLabel, // l10n: Estimated Calories
              style: textTheme.titleMedium?.copyWith(
                color: colorScheme.onPrimary.withOpacity(0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}