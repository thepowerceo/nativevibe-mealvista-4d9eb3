import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:meal_mirror/gen_l10n/app_localizations.dart';
import 'package:meal_mirror/models/identified_food_item.dart';
import 'package:meal_mirror/models/meal_log.dart';
import 'package:meal_mirror/providers/meal_provider.dart';
import 'package:meal_mirror/widgets/shared/shimmer_effect.dart';
import 'package:meal_mirror/utils/extensions.dart'; // For capitalize extension
import 'package:meal_mirror/models/meal.dart';

// ARCHITECTURE: Screen to display and allow editing of AI-analyzed meal details.
class MealDetailScreen extends StatefulWidget {
  final MealLog mealLog;

  const MealDetailScreen({super.key, required this.mealLog});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _mealNameController;
  late TextEditingController _caloriesController;
  late TextEditingController _proteinController;
  late TextEditingController _carbsController;
  late TextEditingController _fatController;
  late TextEditingController _notesController;
  late String _selectedMealType;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _mealNameController = TextEditingController(text: widget.mealLog.mealName);
    _caloriesController = TextEditingController(text: widget.mealLog.estimatedCalories.toString());
    _proteinController = TextEditingController(text: widget.mealLog.estimatedProteinG?.toStringAsFixed(1) ?? '0.0');
    _carbsController = TextEditingController(text: widget.mealLog.estimatedCarbsG?.toStringAsFixed(1) ?? '0.0');
    _fatController = TextEditingController(text: widget.mealLog.estimatedFatG?.toStringAsFixed(1) ?? '0.0');
    _notesController = TextEditingController(text: widget.mealLog.userNotes);
    _selectedMealType = widget.mealLog.mealType;
  }

  @override
  void dispose() {
    _mealNameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveMeal() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final appLocalizations = AppLocalizations.of(context)!;
    final mealProvider = context.read<MealProvider>();

    try {
      final updatedMealLog = widget.mealLog.copyWith(
        mealName: _mealNameController.text,
        estimatedCalories: int.parse(_caloriesController.text),
        estimatedProteinG: double.parse(_proteinController.text),
        estimatedCarbsG: double.parse(_carbsController.text),
        estimatedFatG: double.parse(_fatController.text),
        userNotes: _notesController.text.isEmpty ? null : _notesController.text,
        mealType: _selectedMealType,
        analysisStatus: 'edited', // Mark as edited by user
        updatedAt: DateTime.now());

      await mealProvider.addMeal(updatedMealLog);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(appLocalizations.mealSavedSuccessfully)), // l10n: "Meal saved successfully!"
        );
        context.go('/'); // Navigate back to home
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(appLocalizations.mealSaveFailed(e.toString()))), // l10n: "Failed to log meal: {error}"
        );
      }
      debugPrint('Error saving meal: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(appLocalizations.mealDetailScreenTitle), // l10n: "Meal Details"
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: widget.mealLog.photoUrl,
                    width: 250,
                    height: 250,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                        width: 250,
                        height: 250,
                        color: colorScheme.surfaceContainerHighest),
                    errorWidget: (context, url, error) => Icon(
                      Icons.broken_image,
                      size: 100,
                      color: colorScheme.error),
                    semanticLabel: appLocalizations.mealImageSemanticLabel(widget.mealLog.mealName), // l10n: "Image of {mealName}"
                  ))),
              const SizedBox(height: 24),
              Text(
                appLocalizations.mealDetailsTitle, // l10n: "Meal Details"
                style: textTheme.headlineSmall),
              const SizedBox(height: 16),
              TextFormField(
                controller: _mealNameController,
                decoration: InputDecoration(
                  labelText: appLocalizations.mealNameLabel, // l10n: "Meal Name"
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return appLocalizations.mealNameRequired; // l10n: "Meal name is required."
                  }
                  return null;
                }),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedMealType,
                decoration: InputDecoration(
                  labelText: appLocalizations.mealTypeLabel, // l10n: "Meal Type"
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                items: <String>['breakfast', 'lunch', 'dinner', 'snack', 'meal']
                    .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value.capitalize()));
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedMealType = newValue;
                    });
                  }
                }),
              const SizedBox(height: 16),
              TextFormField(
                controller: _caloriesController,
                decoration: InputDecoration(
                  labelText: appLocalizations.caloriesLabelText, // l10n: "Calories (kcal)"
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return appLocalizations.caloriesRequired; // l10n: "Calories cannot be empty."
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return appLocalizations.invalidCalories; // l10n: "Please enter a valid positive number for calories."
                  }
                  return null;
                }),
              const SizedBox(height: 24),
              Text(
                appLocalizations.macronutrientsLabel, // l10n: "Macronutrients"
                style: textTheme.titleMedium),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _proteinController,
                      decoration: InputDecoration(
                        labelText: appLocalizations.proteinLabel, // l10n: "Protein (g)"
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value == null || value.isEmpty) return null;
                        if (double.tryParse(value) == null || double.parse(value) < 0) {
                          return appLocalizations.enterValidNumber; // l10n: "Please enter a valid number."
                        }
                        return null;
                      })),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _carbsController,
                      decoration: InputDecoration(
                        labelText: appLocalizations.carbsLabel, // l10n: "Carbohydrates (g)"
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value == null || value.isEmpty) return null;
                        if (double.tryParse(value) == null || double.parse(value) < 0) {
                          return appLocalizations.enterValidNumber; // l10n: "Please enter a valid number."
                        }
                        return null;
                      })),
                ]),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fatController,
                decoration: InputDecoration(
                  labelText: appLocalizations.fatLabel, // l10n: "Fat (g)"
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) return null;
                  if (double.tryParse(value) == null || double.parse(value) < 0) {
                    return appLocalizations.enterValidNumber; // l10n: "Please enter a valid number."
                  }
                  return null;
                }),
              const SizedBox(height: 24),
              Text(
                appLocalizations.identifiedItemsTitle, // l10n: "Identified Items"
                style: textTheme.titleMedium),
              const SizedBox(height: 8),
              if (widget.mealLog.identifiedItems.isEmpty)
                Text(
                  appLocalizations.noIdentifiedItems, // l10n: "No specific items identified by AI."
                  style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface.withOpacity(0.7)))
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: widget.mealLog.identifiedItems.length,
                  itemBuilder: (context, index) {
                    final item = widget.mealLog.identifiedItems[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.name, style: textTheme.titleSmall),
                                  if (item.portionText != null)
                                    Text(item.portionText!, style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurface.withOpacity(0.7))),
                                ])),
                            Text(
                              appLocalizations.mealCalories(item.estimatedCalories), // l10n: "{calories} kcal"
                              style: textTheme.bodyMedium),
                          ])));
                  }),
              const SizedBox(height: 24),
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: appLocalizations.userNotesLabel, // l10n: "User Notes (Optional)"
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                maxLines: 3,
                keyboardType: TextInputType.multiline),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _saveMeal,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.check),
                  label: Text(appLocalizations.saveMealButton), // l10n: "Save Meal"
                )),
            ]))));
  }
}