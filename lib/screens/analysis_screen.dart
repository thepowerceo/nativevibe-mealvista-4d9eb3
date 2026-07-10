import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/models/meal_log.dart';
import 'package:macro_muse/providers/meal_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:macro_muse/models/meal.dart';

class AnalysisScreen extends StatelessWidget {
  final MealLog mealLog;

  const AnalysisScreen({super.key, required this.mealLog});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.analysisScreenTitle), // l10n: Meal Analysis
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/'), // Go back to home
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'meal-image-${mealLog.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: CachedNetworkImage(
                  imageUrl: mealLog.photoUrl,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: colorScheme.surfaceContainerHighest,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: colorScheme.onSurface.withOpacity(0.4),
                      size: 64,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              mealLog.mealName,
              style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '${localizations.analysisMealType(mealLog.mealType.name)} - ${localizations.analysisCapturedAt(mealLog.capturedAt.toLocal().hour, mealLog.capturedAt.toLocal().minute)}',
              style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface.withOpacity(0.7)),
            ),
            const SizedBox(height: 24),
            _buildCalorieSummary(context, localizations, mealLog),
            const SizedBox(height: 24),
            if (mealLog.aiSummary != null && mealLog.aiSummary!.isNotEmpty)
              _buildSection(
                context,
                localizations.analysisSummaryTitle, // l10n: AI Summary
                Text(mealLog.aiSummary!, style: textTheme.bodyLarge),
              ),
            if (mealLog.aiSummary != null && mealLog.aiSummary!.isNotEmpty) const SizedBox(height: 24),
            if (mealLog.identifiedItems.isNotEmpty)
              _buildSection(
                context,
                localizations.analysisIdentifiedItemsTitle, // l10n: Identified Items
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: mealLog.identifiedItems
                      .map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Text(
                              '- ${item.name} (${item.estimatedCalories.toInt()} ${localizations.caloriesLabel})',
                              style: textTheme.bodyLarge,
                            ),
                          ))
                      .toList(),
                ),
              ),
            if (mealLog.identifiedItems.isNotEmpty) const SizedBox(height: 24),
            if (mealLog.userNotes != null && mealLog.userNotes!.isNotEmpty)
              _buildSection(
                context,
                localizations.analysisUserNotesTitle, // l10n: Your Notes
                Text(mealLog.userNotes!, style: textTheme.bodyLarge),
              ),
            const SizedBox(height: 32),
            Center(
              child: FilledButton(
                onPressed: () {
                  // FUTURE_WORK: Implement edit meal functionality
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(localizations.analysisEditMealHint)), // l10n: Edit meal functionality coming soon!
                  );
                },
                child: Text(localizations.analysisEditMealButton), // l10n: Edit Meal
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () async {
                  final bool? confirmDelete = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(localizations.analysisConfirmDeleteTitle), // l10n: Delete Meal?
                      content: Text(localizations.analysisConfirmDeleteBody), // l10n: Are you sure you want to delete this meal log?
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: Text(localizations.cancelButton), // l10n: Cancel
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          style: FilledButton.styleFrom(backgroundColor: colorScheme.error),
                          child: Text(localizations.deleteButton), // l10n: Delete
                        ),
                      ],
                    ),
                  );

                  if (confirmDelete == true) {
                    if (context.mounted) {
                      await context.read<MealProvider>().deleteMealLog(mealLog.id);
                      if (context.mounted) {
                        context.go('/'); // Go back to home after deletion
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(localizations.analysisMealDeleted)), // l10n: Meal deleted successfully!
                        );
                      }
                    }
                  }
                },
                style: TextButton.styleFrom(foregroundColor: colorScheme.error),
                child: Text(localizations.analysisDeleteMealButton), // l10n: Delete Meal
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, Widget content) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        content,
      ],
    );
  }

  Widget _buildCalorieSummary(BuildContext context, AppLocalizations localizations, MealLog meal) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Card(
      color: colorScheme.primaryContainer,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localizations.analysisTotalCalories, // l10n: Total Calories
              style: textTheme.titleMedium?.copyWith(color: colorScheme.onPrimaryContainer),
            ),
            const SizedBox(height: 8),
            Text(
              '${meal.estimatedCalories.toInt()} ${localizations.caloriesLabel}', // l10n: {calories} kcal
              style: textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMacroItem(context, localizations.proteinShort, meal.estimatedProteinG.toInt(), colorScheme.onPrimaryContainer),
                _buildMacroItem(context, localizations.carbsShort, meal.estimatedCarbsG.toInt(), colorScheme.onPrimaryContainer),
                _buildMacroItem(context, localizations.fatShort, meal.estimatedFatG.toInt(), colorScheme.onPrimaryContainer),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroItem(BuildContext context, String label, int value, Color color) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          label,
          style: textTheme.labelLarge?.copyWith(color: color.withOpacity(0.8)),
        ),
        Text(
          '${value}g',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}