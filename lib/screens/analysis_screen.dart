import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:macro_muse/gen_l10n/app_localizations.dart';
import 'package:macro_muse/models/meal_entry.dart';
import 'package:macro_muse/providers/meal_provider.dart';
import 'package:macro_muse/services/nv_ai_service.dart';
import 'package:macro_muse/services/nv_auth_service.dart';
import 'package:macro_muse/services/nv_storage_service.dart';
import 'package:macro_muse/widgets/analysis/analysis_detail_card.dart';
import 'package:macro_muse/widgets/analysis/analysis_error_view.dart';
import 'package:macro_muse/widgets/analysis/analysis_loading_skeleton.dart';
import 'package:macro_muse/widgets/analysis/calorie_display_card.dart';
import 'package:provider/provider.dart';
import 'package:macro_muse/services/nv_data_service.dart';
import 'package:macro_muse/models/meal.dart';

class AnalysisScreen extends StatefulWidget {
  final String imagePath;

  const AnalysisScreen({super.key, required this.imagePath});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  MealEntry? _mealEntry;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _performAnalysis();
  }

  Future<void> _performAnalysis() async {
    final aiService = context.read<NVAiService>();
    final storageService = context.read<NVStorageService>();
    final authService = context.read<NVAuthService>();
    final mealProvider = context.read<MealProvider>();
    final localizations = AppLocalizations.of(context)!;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      if (!authService.isSignedIn || authService.currentUser == null) {
        throw Exception('User not signed in.');
      }
      final String ownerUid = authService.currentUser!['id'] as String;

      // 1. Upload image to NV Storage
      final File imageFile = File(widget.imagePath);
      final String storagePath = 'meal_photos/$ownerUid/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String imageUrl = await storageService.upload(storagePath, await imageFile.readAsBytes());

      // 2. Perform AI analysis
      final aiResponse = await aiService.chatVision(
        'Analyze this meal image. Identify food items, estimate total calories, and provide protein, carbs, and fat in grams. Also, give a short summary and a confidence score (0-1). Format as JSON: { "meal_name": "", "estimated_calories": 0, "estimated_protein_g": 0, "estimated_carbs_g": 0, "estimated_fat_g": 0, "ai_summary": "", "ai_confidence": 0.0, "identified_items": [{"name": "", "estimated_calories": 0, "portion_text": ""}] }',
        imageUrl);

      // ARCHITECTURE: Parse AI response into MealEntry model
      final String content = aiResponse['choices'][0]['message']['content'];
      final Map<String, dynamic> parsedContent = jsonDecode(content);

      final MealEntry newMeal = MealEntry(
        id: _nvGeneratedId(),
        ownerUid: ownerUid,
        profileId: ownerUid, // Assuming profileId is same as ownerUid
        mealName: parsedContent['meal_name'] as String? ?? localizations.analysisUnknownFood, // l10n: Unknown Food
        mealType: MealType.meal, // AI doesn't categorize meal type, default to generic
        imageUrl: imageUrl,
        imageStoragePath: storagePath,
        capturedAt: DateTime.now(),
        loggedDate: DateTime.now().toIso8601String().substring(0, 10),
        estimatedCalories: (parsedContent['estimated_calories'] as num?)?.toDouble(),
        estimatedProteinG: (parsedContent['estimated_protein_g'] as num?)?.toDouble(),
        estimatedCarbsG: (parsedContent['estimated_carbs_g'] as num?)?.toDouble(),
        estimatedFatG: (parsedContent['estimated_fat_g'] as num?)?.toDouble(),
        aiSummary: parsedContent['ai_summary'] as String?,
        aiConfidence: (parsedContent['ai_confidence'] as num?)?.toDouble(),
        aiModelSource: 'nv_ai_vision',
        identifiedItems: (parsedContent['identified_items'] as List<dynamic>?)
                ?.map((e) => e as Map<String, dynamic>)
                .toList() ??
            [],
        analysisStatus: 'completed');

      // 3. Add meal to provider (which saves to NVDataService)
      await mealProvider.addMeal(newMeal.toJson());

      setState(() {
        _mealEntry = newMeal;
      });
    } catch (e) {
      debugPrint('Analysis error: $e');
      setState(() {
        _error = localizations.analysisFailedError(e.toString()); // l10n: "Analysis failed: {error}"
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.analysisScreenTitle), // l10n: "Meal Analysis"
      ),
      body: _isLoading
          ? const AnalysisLoadingSkeleton()
          : _error != null
              ? AnalysisErrorView(errorMessage: _error!, onRetry: _performAnalysis)
              : _mealEntry != null
                  ? _buildAnalysisResult(localizations, _mealEntry!)
                  : AnalysisErrorView(
                      errorMessage: localizations.analysisNoResultError, // l10n: "No analysis result available."
                      onRetry: _performAnalysis));
  }

  Widget _buildAnalysisResult(AppLocalizations localizations, MealEntry meal) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.0),
            child: Image.file(
              File(widget.imagePath),
              fit: BoxFit.cover,
              height: 200,
              semanticLabel: localizations.mealImageSemanticLabel, // l10n: "Captured meal image"
            )),
          const SizedBox(height: 16.0),
          CalorieDisplayCard(
            mealName: meal.mealName,
            calories: meal.estimatedCalories,
            aiSummary: meal.aiSummary),
          const SizedBox(height: 16.0),
          AnalysisDetailCard(
            protein: meal.estimatedProteinG,
            carbs: meal.estimatedCarbsG,
            fat: meal.estimatedFatG,
            identifiedItems: meal.identifiedItems),
          const SizedBox(height: 24.0),
          FilledButton(
            onPressed: () {
              // USER_DECISION: Pop back to home after viewing analysis
              context.go('/home');
            },
            child: Text(localizations.analysisDoneButton), // l10n: "Done"
          ),
        ]));
  }
}

String _nvGeneratedId() => '${DateTime.now().microsecondsSinceEpoch}-${identityHashCode(Object())}';
