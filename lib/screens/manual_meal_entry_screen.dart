import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/widgets/manual_meal_form.dart';
import 'package:macro_muse/models/meal.dart';
import 'package:macro_muse/providers/meal_provider.dart';

class ManualMealEntryScreen extends StatelessWidget {
  const ManualMealEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.manualEntryTitle), // l10n: "Manual Meal Entry"
      ),
      body: ManualMealForm(
        onSave: (mealData) {
          // USER_DECISION: For now, just pop back to home after saving.
          // FUTURE_WORK: Integrate with MealProvider to save the meal data.
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localizations.mealSavedSuccessfully)), // l10n: "Meal saved successfully!"
          );
          context.go('/home');
        },
      ),
    );
  }
}