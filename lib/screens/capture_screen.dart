import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/providers/meal_provider.dart';
import 'package:macro_muse/models/meal.dart';

class CaptureScreen extends StatefulWidget {
  final String imagePath;

  const CaptureScreen({super.key, required this.imagePath});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  bool _isProcessing = false;

  Future<void> _processImage() async {
    setState(() {
      _isProcessing = true;
    });

    final mealProvider = context.read<MealProvider>();
    final File imageFile = File(widget.imagePath);

    // USER_DECISION: Directly add meal from photo and trigger AI analysis
    await mealProvider.addMealFromPhoto(imageFile);

    if (mounted) {
      setState(() {
        _isProcessing = false;
      });
      // Navigate back to home, the meal will appear in the list as 'analyzing'
      context.go('/');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.captureProcessingMeal)), // l10n: Processing meal...
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.captureScreenTitle), // l10n: Review Photo
      ),
      body: Column(
        children: [
          Expanded(
            child: Image.file(
              File(widget.imagePath),
              fit: BoxFit.contain,
              semanticLabel: localizations.captureMealImage, // l10n: Captured meal image
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back),
                    label: Text(localizations.captureRetake), // l10n: Retake
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _isProcessing ? null : _processImage,
                    icon: _isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.check),
                    label: Text(localizations.captureAnalyze), // l10n: Analyze Meal
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}