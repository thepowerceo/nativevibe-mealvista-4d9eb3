import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/widgets/shared/shimmer_effect.dart'; // For loading state
import 'package:macro_muse/models/meal.dart';

enum AnalysisState { loading, success, error }

class AnalysisPlaceholderScreen extends StatefulWidget {
  final String imagePath;

  const AnalysisPlaceholderScreen({super.key, required this.imagePath});

  @override
  State<AnalysisPlaceholderScreen> createState() => _AnalysisPlaceholderScreenState();
}

class _AnalysisPlaceholderScreenState extends State<AnalysisPlaceholderScreen> {
  AnalysisState _state = AnalysisState.loading;
  String _analysisResult = '';
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _simulateAnalysis();
  }

  Future<void> _simulateAnalysis() async {
    await Future.delayed(const Duration(seconds: 3)); // Simulate network delay

    if (!mounted) return;

    // Simulate success or error randomly for demonstration
    final bool success = DateTime.now().second % 2 == 0; // 50% chance of success

    if (success) {
      setState(() {
        _state = AnalysisState.success;
        _analysisResult = 'Estimated Calories: 450 kcal\nProtein: 25g, Carbs: 50g, Fat: 20g\nIdentified: Chicken, Rice, Vegetables';
      });
    } else {
      setState(() {
        _state = AnalysisState.error;
        _errorMessage = 'Failed to analyze meal. Please try again.';
      });
    }
  }

  void _saveMeal() {
    // In a real app, this would save the meal data to a database
    // For now, just navigate back to home and show a snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.analysisMealSaved)), // l10n: "Meal saved successfully!"
    );
    context.go('/'); // Navigate back to home
  }

  void _retryAnalysis() {
    setState(() {
      _state = AnalysisState.loading;
      _errorMessage = '';
    });
    _simulateAnalysis();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.analysisTitle), // l10n: "Meal Analysis"
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.0),
              child: Image.file(
                File(widget.imagePath),
                fit: BoxFit.cover,
                height: 250,
                semanticLabel: localizations.analysisCapturedMealImage, // l10n: "Captured meal image"
              )),
            const SizedBox(height: 24),
            Text(
              localizations.analysisResults, // l10n: "Analysis Results"
              style: textTheme.headlineSmall),
            const SizedBox(height: 16),
            _buildAnalysisContent(localizations, colorScheme, textTheme),
            const SizedBox(height: 24),
            if (_state == AnalysisState.success)
              FilledButton.icon(
                onPressed: _saveMeal,
                icon: const Icon(Icons.save),
                label: Text(localizations.analysisSaveMeal), // l10n: "Save Meal"
              ),
            if (_state == AnalysisState.error)
              FilledButton.icon(
                onPressed: _retryAnalysis,
                icon: const Icon(Icons.refresh),
                label: Text(localizations.analysisRetry), // l10n: "Retry Analysis"
              ),
          ])));
  }

  Widget _buildAnalysisContent(AppLocalizations localizations, ColorScheme colorScheme, TextTheme textTheme) {
    switch (_state) {
      case AnalysisState.loading:
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(height: 20, width: double.infinity, color: Colors.white),
              const SizedBox(height: 8),
              Container(height: 20, width: double.infinity, color: Colors.white),
              const SizedBox(height: 8),
              Container(height: 20, width: 150, color: Colors.white),
            ]);
      case AnalysisState.success:
        return Card(
          color: colorScheme.surfaceContainerLow,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              _analysisResult,
              style: textTheme.bodyLarge)));
      case AnalysisState.error:
        return Card(
          color: colorScheme.errorContainer,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Icon(Icons.error_outline, color: colorScheme.onErrorContainer, size: 40),
                const SizedBox(height: 8),
                Text(
                  _errorMessage,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(color: colorScheme.onErrorContainer)),
              ])));
    }
  }
}