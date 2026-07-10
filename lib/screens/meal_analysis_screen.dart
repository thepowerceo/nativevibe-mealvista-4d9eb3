import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dart:io'; // For File

// USER_DECISION: Using a StatefulWidget to manage loading state for AI analysis.
class MealAnalysisScreen extends StatefulWidget {
  final String imagePath;

  const MealAnalysisScreen({super.key, required this.imagePath});

  @override
  State<MealAnalysisScreen> createState() => _MealAnalysisScreenState();
}

class _MealAnalysisScreenState extends State<MealAnalysisScreen> {
  bool _isLoading = true;
  // FUTURE_WORK: Replace with actual AI analysis results.
  Map<String, dynamic>? _analysisResults;

  @override
  void initState() {
    super.initState();
    _performAnalysis();
  }

  // ARCHITECTURE: Simulates AI analysis with a delay.
  Future<void> _performAnalysis() async {
    // TRADEOFF: Simulating network delay for AI analysis.
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      // FUTURE_WORK: Populate with real data from AI service.
      _analysisResults = {
        'mealName': 'Mixed Salad with Chicken',
        'calories': '450 kcal',
        'protein': '30g',
        'carbs': '25g',
        'fat': '25g',
        'ingredients': ['Lettuce', 'Tomato', 'Cucumber', 'Grilled Chicken', 'Olive Oil', 'Balsamic Vinegar'],
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Analysis'),
        backgroundColor: colorScheme.surfaceContainerHighest,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Display the captured image
            ClipRRect(
              borderRadius: BorderRadius.circular(12.0),
              child: Image.file(
                File(widget.imagePath),
                fit: BoxFit.cover,
                height: 250,
                semanticLabel: 'Captured meal image for analysis',
              ),
            ),
            const SizedBox(height: 24.0),

            _isLoading
                ? Column(
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16.0),
                      Text(
                        'Analyzing your meal...', // l10n: "Analyzing your meal..."
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        'This might take a few moments.', // l10n: "This might take a few moments."
                        style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface.withOpacity(0.7)),
                      ),
                    ],
                  )
                : _analysisResults == null
                    ? Column(
                        children: [
                          Icon(Icons.error_outline, size: 64, color: colorScheme.error),
                          const SizedBox(height: 16.0),
                          Text(
                            'Analysis failed.', // l10n: "Analysis failed."
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8.0),
                          Text(
                            'Could not analyze the meal. Please try again.', // l10n: "Could not analyze the meal. Please try again."
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface.withOpacity(0.7)),
                          ),
                          const SizedBox(height: 24.0),
                          FilledButton.icon(
                            onPressed: () => context.pop(),
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Capture New Photo'), // l10n: "Capture New Photo"
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _analysisResults!['mealName'],
                            style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16.0),
                          Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Estimated Nutrition:', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)), // l10n: "Estimated Nutrition:"
                                  const Divider(height: 24),
                                  _buildNutritionRow(context, 'Calories', _analysisResults!['calories'], Icons.local_fire_department),
                                  _buildNutritionRow(context, 'Protein', _analysisResults!['protein'], Icons.fitness_center),
                                  _buildNutritionRow(context, 'Carbohydrates', _analysisResults!['carbs'], Icons.grain),
                                  _buildNutritionRow(context, 'Fat', _analysisResults!['fat'], Icons.fastfood),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16.0),
                          Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Identified Ingredients:', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)), // l10n: "Identified Ingredients:"
                                  const Divider(height: 24),
                                  Wrap(
                                    spacing: 8.0,
                                    runSpacing: 8.0,
                                    children: (_analysisResults!['ingredients'] as List<dynamic>)
                                        .map((ingredient) => Chip(
                                              label: Text(ingredient),
                                              backgroundColor: colorScheme.surfaceContainerHighest,
                                              labelStyle: textTheme.bodySmall,
                                            ))
                                        .toList(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24.0),
                          FilledButton.icon(
                            onPressed: () {
                              // FUTURE_WORK: Implement logging the meal to user's history.
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Meal logged (feature coming soon)!')), // l10n: "Meal logged (feature coming soon)!"
                              );
                              context.go('/home'); // Navigate back to home or meal log
                            },
                            icon: const Icon(Icons.add_task),
                            label: const Text('Log Meal'), // l10n: "Log Meal"
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              textStyle: textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          OutlinedButton.icon(
                            onPressed: () => context.pop(),
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('Retake Photo'), // l10n: "Retake Photo"
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              textStyle: textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionRow(BuildContext context, String label, String value, IconData icon) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: colorScheme.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label, // l10n: "Label"
              style: textTheme.bodyLarge,
            ),
          ),
          Text(
            value, // l10n: "Value"
            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}