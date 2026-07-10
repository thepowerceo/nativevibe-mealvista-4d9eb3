import 'dart:convert';
import 'package:meal_mirror/services/ai_service.dart';

/// Service to handle AI-powered nutritional analysis of meal images.
class AiNutritionService {
  final AiService _aiService;

  /// Constructs an [AiNutritionService] with the given [AiService] implementation.
  AiNutritionService(this._aiService);

  /// Analyzes a meal image using AI and returns a nutritional breakdown.
  ///
  /// The AI is prompted to return a JSON string containing meal details,
  /// estimated calories, macronutrients, and notes.
  ///
  /// [imageUrl] The public URL of the image to analyze.
  /// Returns a [Future] that completes with a [Map<String, dynamic>] containing
  /// the parsed nutritional data, or a fallback map if analysis fails.
  // ARCHITECTURE: Uses AI service to analyze meal images.
  // USER_DECISION: AI is prompted to return a JSON string for easy parsing.
  Future<Map<String, dynamic>> analyzeMealImage(String imageUrl) async {
    const String prompt = '''
    Analyze the food in this image and provide a detailed nutritional breakdown in JSON format.
    Include:
    - "mealName": A concise name for the meal.
    - "ingredients": A list of identified ingredients.
    - "calories": Estimated total calories (integer).
    - "protein": Estimated protein in grams (integer).
    - "carbohydrates": Estimated carbohydrates in grams (integer).
    - "fat": Estimated fat in grams (integer).
    - "notes": Any additional observations or uncertainties.

    Example JSON response:
    {
      "mealName": "Chicken Salad with Avocado",
      "ingredients": ["grilled chicken", "lettuce", "tomato", "cucumber", "avocado", "lemon vinaigrette"],
      "calories": 450,
      "protein": 35,
      "carbohydrates": 20,
      "fat": 28,
      "notes": "Portion size appears moderate. Dressing type might affect calorie count."
    }
    ''';

    try {
      final aiResponse = await _aiService.chatVision(prompt, imageUrl);
      final content = aiResponse['choices']?[0]?['message']?['content'] as String?;

      if (content == null || content.isEmpty) {
        throw Exception('AI response content is empty.');
      }

      // Attempt to parse the content as JSON
      final jsonResponse = jsonDecode(content) as Map<String, dynamic>;
      return jsonResponse;
    } catch (e) {
      // TRADEOFF: Catching broad exceptions for AI service calls to provide a graceful fallback.
      print('Error analyzing meal image with AI: $e');
      // FUTURE_WORK: Implement more sophisticated error handling and fallback strategies.
      return {
        'mealName': 'Unknown Meal',
        'ingredients': ['Could not identify ingredients'],
        'calories': 0,
        'protein': 0,
        'carbohydrates': 0,
        'fat': 0,
        'notes': 'Failed to analyze image: ${e.toString()}',
      };
    }
  }
}