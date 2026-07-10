import 'package:flutter/material.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/models/meal.dart';

class ManualMealForm extends StatefulWidget {
  final Function(Map<String, dynamic>) onSave;

  const ManualMealForm({super.key, required this.onSave});

  @override
  State<ManualMealForm> createState() => _ManualMealFormState();
}

class _ManualMealFormState extends State<ManualMealForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _mealNameController = TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();
  final TextEditingController _proteinController = TextEditingController();
  final TextEditingController _carbsController = TextEditingController();
  final TextEditingController _fatController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _mealNameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isLoading = true;
      });

      final mealData = {
        'meal_name': _mealNameController.text,
        'estimated_calories': double.tryParse(_caloriesController.text) ?? 0.0,
        'estimated_protein_g': double.tryParse(_proteinController.text) ?? 0.0,
        'estimated_carbs_g': double.tryParse(_carbsController.text) ?? 0.0,
        'estimated_fat_g': double.tryParse(_fatController.text) ?? 0.0,
        'captured_at': DateTime.now().toIso8601String(),
        'meal_type': 'meal', // Default to 'meal' for manual entry
        'photo_url': '', // No photo for manual entry
        'photo_storage_path': '', // No photo for manual entry
        'analysis_status': 'completed', // Manual entry is considered completed
        'identified_items': [], // No AI identified items for manual entry
      };

      await widget.onSave(mealData);

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String? _validateNumber(String? value, AppLocalizations appLocalizations) {
    if (value == null || value.isEmpty) {
      return null; // Optional fields
    }
    if (double.tryParse(value) == null) {
      return appLocalizations.enterValidNumber; // l10n: "Please enter a valid number."
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _mealNameController,
              decoration: InputDecoration(
                labelText: appLocalizations.mealName, // l10n: "Meal Name"
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return appLocalizations.mealNameRequired; // l10n: "Meal name is required."
                }
                return null;
              },
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.text,
              autofocus: true,
            ),
            const SizedBox(height: 16.0),
            TextFormField(
              controller: _caloriesController,
              decoration: InputDecoration(
                labelText: appLocalizations.calories, // l10n: "Calories"
                border: const OutlineInputBorder(),
              ),
              validator: (value) => _validateNumber(value, appLocalizations),
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16.0),
            TextFormField(
              controller: _proteinController,
              decoration: InputDecoration(
                labelText: appLocalizations.proteinGrams, // l10n: "Protein (g)"
                border: const OutlineInputBorder(),
              ),
              validator: (value) => _validateNumber(value, appLocalizations),
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16.0),
            TextFormField(
              controller: _carbsController,
              decoration: InputDecoration(
                labelText: appLocalizations.carbsGrams, // l10n: "Carbs (g)"
                border: const OutlineInputBorder(),
              ),
              validator: (value) => _validateNumber(value, appLocalizations),
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16.0),
            TextFormField(
              controller: _fatController,
              decoration: InputDecoration(
                labelText: appLocalizations.fatGrams, // l10n: "Fat (g)"
                border: const OutlineInputBorder(),
              ),
              validator: (value) => _validateNumber(value, appLocalizations),
              textInputAction: TextInputAction.done,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24.0),
            FilledButton.icon(
              onPressed: _isLoading ? null : _submitForm,
              icon: _isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                        semanticLabel: AppLocalizations.of(context)!.savingMeal, // l10n: "Saving meal"
                      ),
                    )
                  : const Icon(Icons.save),
              label: Text(appLocalizations.saveMeal), // l10n: "Save Meal"
            ),
          ],
        ),
      ),
    );
  }
}