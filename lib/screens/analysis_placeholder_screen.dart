import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/models/meal_log.dart';
import 'package:macro_muse/providers/meal_provider.dart';
import 'package:macro_muse/services/api_service.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart'; // For displaying images from network (e.g., if picked from web gallery)

enum AnalysisState {
  loading,
  analyzing,
  results,
  error,
}

class AnalysisPlaceholderScreen extends StatefulWidget {
  final String imagePath; // Path to the captured image

  const AnalysisPlaceholderScreen({super.key, required this.imagePath});

  @override
  State<AnalysisPlaceholderScreen> createState() => _AnalysisPlaceholderScreenState();
}

class _AnalysisPlaceholderScreenState extends State<AnalysisPlaceholderScreen> {
  AnalysisState _analysisState = AnalysisState.loading;
  String? _foodName;
  double? _calories;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startAnalysis();
  }

  Future<void> _startAnalysis() async {
    setState(() {
      _analysisState = AnalysisState.analyzing;
      _errorMessage = null;
    });

    try {
      // Simulate AI analysis with a delay
      await Future.delayed(const Duration(seconds: 3));

      // ARCHITECTURE: Use NVAiService for actual AI analysis.
      // For now, mock data.
      final apiService = context.read<ApiService>();
      String? imageUrl;

      if (kIsWeb) {
        // On web, if imagePath is a local file path, it needs to be uploaded first
        // or converted to a data URI. For simplicity, we'll assume it's a web-accessible URL
        // if it starts with http/https, otherwise, it's a local file path from image_picker.
        // For a real web app, you'd upload the file to NVStorageService first.
        if (widget.imagePath.startsWith('http')) {
          imageUrl = widget.imagePath;
        } else {
          // This path is from image_picker on web, which is a blob URL or data URI.
          // For a real AI call, you'd need to upload it to NVStorageService first.
          // For this placeholder, we'll just use a dummy URL.
          imageUrl = 'https://via.placeholder.com/150/0000FF/FFFFFF?text=WebImage';
        }
      } else {
        // For native, upload the image to NVStorageService first to get a public URL
        // before sending it to NVAiService.
        final File imageFile = File(widget.imagePath);
        final Uint8List bytes = await imageFile.readAsBytes();
        // USER_DECISION: Upload image to NativeVibe Storage before AI analysis.
        imageUrl = await apiService.storage.upload(
          'meal_images/${DateTime.now().millisecondsSinceEpoch}.jpg',
          bytes,
          contentType: 'image/jpeg',
        );
      }

      if (imageUrl == null) {
        throw Exception('Failed to get image URL for AI analysis.');
      }

      // Call AI service (mocked for now)
      // final aiResponse = await apiService.ai.chatVision(
      //   'Identify the food in this image and estimate its calorie count per serving. Provide only the food name and calorie count.',
      //   imageUrl,
      // );
      // Parse aiResponse to get foodName and calories.

      // Mock results
      _foodName = 'Spaghetti Bolognese';
      _calories = 650.0;

      setState(() {
        _analysisState = AnalysisState.results;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = AppLocalizations.of(context)!.analysisFailed(e.toString()); // l10n: "Analysis failed: {error}"
        _analysisState = AnalysisState.error;
      });
    }
  }

  Future<void> _saveMeal() async {
    if (_foodName == null || _calories == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.noAnalysisToSave)), // l10n: "No analysis results to save."
      );
      return;
    }

    try {
      final mealProvider = context.read<MealProvider>();
      final newMeal = MealLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(), // Unique ID
        name: _foodName!,
        calories: _calories!,
        date: DateTime.now(),
        imageUrl: widget.imagePath, // Use the local path for now, or the uploaded URL if available
      );
      await mealProvider.addMealLog(newMeal);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.mealSavedSuccessfully)), // l10n: "Meal saved successfully!"
        );
        context.go('/'); // Go back to home screen
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.failedToSaveMeal(e.toString()))), // l10n: "Failed to save meal: {error}"
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mealAnalysis), // l10n: "Meal Analysis"
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Display the captured image
            Container(
              height: 300,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: kIsWeb && widget.imagePath.startsWith('http')
                  ? CachedNetworkImage(
                      imageUrl: widget.imagePath,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                      errorWidget: (context, url, error) => const Icon(Icons.error),
                      semanticLabel: l10n.capturedMealImage, // l10n: "Captured meal image"
                    )
                  : Image.file(
                      File(widget.imagePath),
                      fit: BoxFit.cover,
                      semanticLabel: l10n.capturedMealImage, // l10n: "Captured meal image"
                    ),
            ),
            const SizedBox(height: 24),
            _buildAnalysisContent(l10n, colorScheme),
            const SizedBox(height: 24),
            if (_analysisState == AnalysisState.results)
              FilledButton.icon(
                onPressed: _saveMeal,
                icon: const Icon(Icons.save),
                label: Text(l10n.saveMeal), // l10n: "Save Meal"
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
            if (_analysisState == AnalysisState.error)
              OutlinedButton.icon(
                onPressed: _startAnalysis,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retryAnalysis), // l10n: "Retry Analysis"
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.go('/'), // Go back to home
              child: Text(l10n.backToHome), // l10n: "Back to Home"
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisContent(AppLocalizations l10n, ColorScheme colorScheme) {
    switch (_analysisState) {
      case AnalysisState.loading:
      case AnalysisState.analyzing:
        return Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              l10n.analyzingMeal, // l10n: "Analyzing meal..."
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.thisMayTakeAMoment, // l10n: "This may take a moment as AI processes the image."
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface.withOpacity(0.7)),
            ),
          ],
        );
      case AnalysisState.results:
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.analysisComplete, // l10n: "Analysis Complete!"
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: colorScheme.primary),
                ),
                const Divider(height: 24),
                _buildResultRow(l10n.foodName, _foodName ?? l10n.notAvailable, Icons.restaurant_menu, colorScheme), // l10n: "Food Name", "N/A"
                const SizedBox(height: 12),
                _buildResultRow(l10n.calories, '${_calories?.toStringAsFixed(0) ?? l10n.notAvailable} kcal', Icons.local_fire_department, colorScheme), // l10n: "Calories", "N/A"
              ],
            ),
          ),
        );
      case AnalysisState.error:
        return Card(
          color: colorScheme.errorContainer,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Icon(Icons.warning_amber, color: colorScheme.onErrorContainer, size: 48),
                const SizedBox(height: 16),
                Text(
                  l10n.analysisFailedTitle, // l10n: "Analysis Failed"
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: colorScheme.onErrorContainer),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage ?? l10n.unknownError, // l10n: "An unknown error occurred."
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colorScheme.onErrorContainer),
                ),
              ],
            ),
          ),
        );
    }
  }

  Widget _buildResultRow(String label, String value, IconData icon, ColorScheme colorScheme) {
    return Row(
      children: [
        Icon(icon, color: colorScheme.secondary, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(color: colorScheme.onSurface.withOpacity(0.8)),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }
}