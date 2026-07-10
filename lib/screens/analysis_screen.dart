import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/models/meal_entry.dart';
import 'package:macro_muse/providers/meal_provider.dart';
import 'package:macro_muse/widgets/analysis/analysis_detail_card.dart';
import 'package:macro_muse/widgets/analysis/analysis_error_view.dart';
import 'package:macro_muse/widgets/analysis/analysis_loading_skeleton.dart';
import 'package:macro_muse/widgets/analysis/calorie_display_card.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.analysisScreenTitle), // l10n: Analysis
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'))),
      body: Consumer<MealProvider>(
        builder: (context, provider, child) {
          // ARCHITECTURE: Use AnimatedSwitcher for smooth transitions between states.
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _buildBody(context, provider, localizations, textTheme, colorScheme));
        }));
  }

  Widget _buildBody(
    BuildContext context,
    MealProvider provider,
    AppLocalizations localizations,
    TextTheme textTheme,
    ColorScheme colorScheme) {
    final mealEntry = provider.activeMealEntry;

    if (provider.isLoading && mealEntry == null) {
      return const AnalysisLoadingSkeleton();
    }

    if (provider.error != null) {
      return AnalysisErrorView(
        error: provider.error!,
        onRetry: () {
          // FUTURE_WORK: Implement a retry mechanism in the provider.
        });
    }

    if (mealEntry == null) {
      return Center(
        child: Text(localizations.analysisNoData), // l10n: No meal data available.
      );
    }

    if (mealEntry.analysisStatus == 'pending' || mealEntry.analysisStatus == 'analyzing') {
      return AnalysisLoadingSkeleton(mealEntry: mealEntry);
    }

    if (mealEntry.analysisStatus == 'failed') {
      return AnalysisErrorView(
        error: localizations.analysisFailedError, // l10n: The AI analysis failed. Please try again.
        onRetry: () {
          // FUTURE_WORK: Implement a retry mechanism in the provider.
        });
    }

    // Success state
    return _buildSuccessView(context, mealEntry, localizations, textTheme, colorScheme);
  }

  Widget _buildSuccessView(
    BuildContext context,
    MealEntry mealEntry,
    AppLocalizations localizations,
    TextTheme textTheme,
    ColorScheme colorScheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Hero(
            tag: 'meal-image-${mealEntry.id}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.0),
              child: CachedNetworkImage(imageUrl: 
                mealEntry.imageUrl,
                height: 250,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 250,
                  color: colorScheme.surfaceContainerHighest,
                  child: const Center(child: CircularProgressIndicator())),
                errorWidget: (context, url, error) => Container(
                  height: 250,
                  color: colorScheme.surfaceContainerHighest,
                  child: Icon(
                    Icons.broken_image,
                    size: 48,
                    color: colorScheme.onSurface.withOpacity(0.5)))))),
          const SizedBox(height: 24),
          Text(
            mealEntry.primaryFoodName ?? localizations.analysisUnknownFood, // l10n: Unknown Food
            style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center),
          const SizedBox(height: 16),
          CalorieDisplayCard(calories: mealEntry.estimatedCalories?.toInt() ?? 0),
          const SizedBox(height: 24),
          if (mealEntry.aiSummary != null)
            AnalysisDetailCard(
              title: localizations.analysisAiSummaryTitle, // l10n: AI Summary
              content: mealEntry.aiSummary!),
          const SizedBox(height: 32),
          FilledButton.icon(
            icon: const Icon(Icons.check_circle_outline),
            label: Text(localizations.analysisLogMealButton), // l10n: Log This Meal
            onPressed: () {
              // USER_DECISION: Navigating home after logging implies success.
              context.go('/');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(localizations.analysisMealLoggedSuccess)), // l10n: Meal successfully logged!
              );
            },
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16))),
          const SizedBox(height: 12),
          TextButton(
            child: Text(localizations.analysisDiscardButton), // l10n: Discard & Retake
            onPressed: () {
              // FUTURE_WORK: Implement deletion logic in MealProvider.
              context.go('/capture');
            }),
        ]));
  }
}