import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/providers/meal_provider.dart';
import 'package:macro_muse/widgets/manual_meal_form.dart';
import 'package:macro_muse/models/meal.dart';

class ManualMealEntryScreen extends StatelessWidget {
  const ManualMealEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final mealProvider = context.read<MealProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.manualMealEntryScreenTitle), // l10n: Manual Meal Entry
      ),
      body: ManualMealForm(
        onSave: (mealData) async {
          await mealProvider.addManualMeal(mealData);
          if (context.mounted) {
            context.go('/'); // Navigate back to home after saving
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(localizations.manualMealEntrySaved)), // l10n: Meal saved successfully!
            );
          }
        },
      ),
    );
  }
}