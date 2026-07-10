import 'dart:async'; // For Future.delayed

/// Represents the nutritional analysis result for a meal.
class MealAnalysisResult {
  final String description;
  final int calories;
  final double proteinGrams;
  final double carbGrams;
  final double fatGrams;

  /// Constructs a [MealAnalysisResult].
  MealAnalysisResult({
    required this.description,
    required this.calories,
    required this.proteinGrams,
    required this.carbGrams,
    required this.fatGrams,
  });

  /// Factory constructor to create a mock [MealAnalysisResult] for testing or placeholder purposes.
  factory MealAnalysisResult.mock() {
    return MealAnalysisResult(
      description: 'Mixed greens salad with grilled chicken and avocado',
      calories: 450,
      proteinGrams: 35.0,
      carbGrams: 20.0,
      fatGrams: 25.0,
    );
  }
}

/// A service to simulate AI-driven meal image analysis.
///
/// This mock implementation simulates network delay and returns placeholder nutritional data.
class AiAnalysisService {
  /// Simulates an AI analysis of a meal image.
  ///
  /// Takes an [imagePath] (e.g., a local file path or URL) and returns
  /// a [MealAnalysisResult] after a simulated delay.
  // ARCHITECTURE: Mock method to simulate AI analysis with a delay.
  Future<MealAnalysisResult> analyzeImage(String imagePath) async {
    // Simulate network or AI processing delay
    await Future.delayed(const Duration(seconds: 3));

    // Return placeholder nutritional data
    return MealAnalysisResult.mock();
  }
}