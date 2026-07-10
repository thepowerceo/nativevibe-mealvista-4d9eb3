import 'package:flutter/material.dart';
import 'package:meal_mirror/gen_l10n/app_localizations.dart';

class HistoryEmptyState extends StatelessWidget {
  final VoidCallback onAddMeal;

  const HistoryEmptyState({super.key, required this.onAddMeal});

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history_toggle_off,
              size: 80,
              color: colorScheme.onSurfaceVariant.withOpacity(0.6),
            ),
            const SizedBox(height: 24.0),
            Text(
              appLocalizations.historyEmptyTitle, // l10n: "No Meals Logged Yet!"
              style: textTheme.headlineSmall?.copyWith(color: colorScheme.onSurface),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12.0),
            Text(
              appLocalizations.historyEmptySubtitle, // l10n: "Start tracking your meals by adding your first entry."
              style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32.0),
            FilledButton.icon(
              onPressed: onAddMeal,
              icon: const Icon(Icons.add),
              label: Text(appLocalizations.addFirstMealButton), // l10n: "Add Your First Meal"
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                textStyle: textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}