import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:macro_muse/models/meal_log.dart';
import 'package:macro_muse/widgets/home/meal_log_card.dart';
import 'package:macro_muse/widgets/shared/shimmer_effect.dart';
import 'package:macro_muse/widgets/shared/meal_log_skeleton.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';

class TodaysMealsList extends StatelessWidget {
  final List<MealLog> meals;
  final bool isLoading;
  final String? error;

  const TodaysMealsList({
    super.key,
    required this.meals,
    required this.isLoading,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const _LoadingState();
    }

    if (error != null) {
      return _ErrorState(error: error!);
    }

    if (meals.isEmpty) {
      return const _EmptyState();
    }

    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: meals.length,
      itemBuilder: (BuildContext context, int index) {
        final meal = meals[index];
        return MealLogCard(
          meal: meal,
          onTap: () => context.push('/analysis/${meal.id}', extra: meal), // USER_DECISION: Navigate to analysis screen on tap
        );
      },
      separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 12));
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(3, (int index) => const MealLogSkeleton()));
  }
}

class _ErrorState extends StatelessWidget {
  final String error;
  const _ErrorState({required this.error});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.error,
              size: 48,
              semanticLabel: 'Error'),
            const SizedBox(height: 16),
            Text(
              appLocalizations.errorLoadingMeals, // l10n: "Error loading meals"
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              error,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center),
          ])));
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              Icons.fastfood_outlined,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
              size: 64,
              semanticLabel: 'No meals'),
            const SizedBox(height: 24),
            Text(
              appLocalizations.noMealsLoggedToday, // l10n: "No meals logged yet today"
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              appLocalizations.useCameraButtonToStart, // l10n: "Use the camera button below to get started!"
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
              textAlign: TextAlign.center),
          ])));
  }
}