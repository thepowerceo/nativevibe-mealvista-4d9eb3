import 'package:flutter/material.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';

class CalorieDisplayCard extends StatelessWidget {
  final String mealName;
  final double? calories;
  final String? aiSummary;

  const CalorieDisplayCard({
    super.key,
    required this.mealName,
    this.calories,
    this.aiSummary,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mealName,
              style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.onPrimaryContainer),
            ),
            const SizedBox(height: 8.0),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  calories != null ? calories!.toStringAsFixed(0) : '--',
                  style: textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.onPrimaryContainer),
                ),
                const SizedBox(width: 4.0),
                Text(
                  localizations.caloriesLabel, // l10n: "kcal"
                  style: textTheme.titleLarge?.copyWith(color: colorScheme.onPrimaryContainer.withOpacity(0.8)),
                ),
              ],
            ),
            if (aiSummary != null && aiSummary!.isNotEmpty) ...[
              const SizedBox(height: 12.0),
              Text(
                aiSummary!,
                style: textTheme.bodyMedium?.copyWith(color: colorScheme.onPrimaryContainer.withOpacity(0.8)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}