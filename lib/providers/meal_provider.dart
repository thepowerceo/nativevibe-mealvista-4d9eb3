import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:macro_muse/models/meal_log.dart';
import 'package:macro_muse/services/nv_data_service.dart';
import 'package:macro_muse/services/nv_storage_service.dart';
import 'package:macro_muse/services/nv_ai_service.dart';
import 'package:macro_muse/providers/auth_controller.dart';

class MealProvider extends ChangeNotifier {
  final NVDataService _dataService;
  final NVStorageService _storageService;
  final NVAiService _aiService;
  final AuthController _authController;

  List<MealLog> _todaysMeals = [];
  bool _isLoading = false;
  String? _error;

  List<MealLog> get todaysMeals => _todaysMeals;
  bool get isLoading => _isLoading;
  String? get error => _error;

  MealProvider(this._dataService, this._storageService, this._aiService, this._authController) {
    _authController.addListener(_onAuthChange);
    fetchTodaysMeals();
  }

  @override
  void dispose() {
    _authController.removeListener(_onAuthChange);
    super.dispose();
  }

  void _onAuthChange() {
    // Clear meals and refetch if user changes
    _todaysMeals = [];
    _error = null;
    notifyListeners();
    fetchTodaysMeals();
  }

  Future<void> fetchTodaysMeals() async {
    if (!_authController.isSignedIn) {
      _todaysMeals = [];
      _error = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final List<Map<String, dynamic>> docs = await _dataService.list('meal_logs');
      final List<MealLog> allMeals = docs.map((json) => MealLog.fromJson(json)).toList();

      final String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      _todaysMeals = allMeals.where((meal) => meal.loggedDate == today).toList();
      _todaysMeals.sort((a, b) => b.capturedAt.compareTo(a.capturedAt)); // Newest first
    } catch (e) {
      _error = e.toString();
      debugPrint('Error fetching today\'s meals: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<MealLog?> addMealFromPhoto(File imageFile) async {
    if (!_authController.isSignedIn || _authController.currentUser == null) {
      _error = 'User not signed in.';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final String userId = _authController.currentUser!['id'] as String;
      final String mealId = _nvGeneratedId();
      final String storagePath = 'meal_photos/$userId/$mealId.jpg';

      // 1. Upload image to NV Storage
      final String photoUrl = await _storageService.upload(storagePath, onPressed: () => imageFile.readAsBytesSync(), contentType: 'image/jpeg');

      // 2. Create a pending MealLog entry
      final now = DateTime.now();
      MealLog newMeal = MealLog(
        id: mealId,
        ownerUid: userId,
        profileId: userId,
        mealName: 'Analyzing Meal...', // Placeholder name
        mealType: MealType.meal,
        photoUrl: photoUrl,
        photoStoragePath: storagePath,
        capturedAt: now,
        loggedDate: DateFormat('yyyy-MM-dd').format(now),
        estimatedCalories: 0.0,
        analysisStatus: AnalysisStatus.analyzing,
        createdAt: now,
        updatedAt: now);

      await _dataService.create('meal_logs', onPressed: () => newMeal.toJson(), docId: mealId);
      _todaysMeals.insert(0, newMeal); // Add to list immediately for UI feedback
      notifyListeners();

      // 3. Trigger AI analysis
      final aiResult = await _aiService.chatVision(
        'Analyze this meal image. Identify the main food items, estimate total calories, protein, carbs, and fat in grams. Provide a brief summary and a list of identified items with their estimated calories and portion text. Respond in JSON format only.',
        photoUrl);

      // 4. Parse AI result and update MealLog
      final String aiResponseContent = aiResult['choices'][0]['message']['content'] as String;
      final Map<String, dynamic> parsedAiResult = jsonDecode(aiResponseContent) as Map<String, dynamic>;

      newMeal = newMeal.copyWith(
        mealName: parsedAiResult['meal_name'] as String? ?? 'Analyzed Meal',
        estimatedCalories: (parsedAiResult['estimated_calories'] as num?)?.toDouble() ?? 0.0,
        estimatedProteinG: (parsedAiResult['estimated_protein_g'] as num?)?.toDouble() ?? 0.0,
        estimatedCarbsG: (parsedAiResult['estimated_carbs_g'] as num?)?.toDouble() ?? 0.0,
        estimatedFatG: (parsedAiResult['estimated_fat_g'] as num?)?.toDouble() ?? 0.0,
        servingSizeText: parsedAiResult['serving_size_text'] as String?,
        aiSummary: parsedAiResult['ai_summary'] as String?,
        aiConfidence: (parsedAiResult['ai_confidence'] as num?)?.toDouble(),
        identifiedItems: (parsedAiResult['identified_items'] as List<dynamic>?)
                ?.map((e) => IdentifiedItem.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        analysisStatus: AnalysisStatus.completed,
        updatedAt: DateTime.now());

      await _dataService.update('meal_logs', mealId, newMeal.toJson());

      // Update the meal in the list
      final index = _todaysMeals.indexWhere((m) => m.id == mealId);
      if (index != -1) {
        _todaysMeals[index] = newMeal;
      }
    } on NVAiQuotaExceeded catch (e) {
      _error = 'AI quota exceeded. Please try again later. Remaining: ${e.remaining}';
      debugPrint('AI Quota Exceeded: $_error');
      // Update meal status to failed if quota exceeded
      final index = _todaysMeals.indexWhere((m) => m.id == mealId);
      if (index != -1) {
        _todaysMeals[index] = _todaysMeals[index].copyWith(
          analysisStatus: AnalysisStatus.failed,
          lastErrorMessage: _error,
          updatedAt: DateTime.now());
        await _dataService.update('meal_logs', mealId, _todaysMeals[index].toJson());
      }
    } catch (e) {
      _error = 'Failed to analyze meal: $e';
      debugPrint('Error adding meal from photo: $_error');
      // Update meal status to failed
      final index = _todaysMeals.indexWhere((m) => m.id == mealId);
      if (index != -1) {
        _todaysMeals[index] = _todaysMeals[index].copyWith(
          analysisStatus: AnalysisStatus.failed,
          lastErrorMessage: _error,
          updatedAt: DateTime.now());
        await _dataService.update('meal_logs', mealId, _todaysMeals[index].toJson());
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return null; // Return null if there was an error or analysis is still pending
  }

  Future<void> addManualMeal(Map<String, dynamic> mealData) async {
    if (!_authController.isSignedIn || _authController.currentUser == null) {
      _error = 'User not signed in.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final String userId = _authController.currentUser!['id'] as String;
      final String mealId = _nvGeneratedId();
      final now = DateTime.now();

      final MealLog newMeal = MealLog(
        id: mealId,
        ownerUid: userId,
        profileId: userId,
        mealName: mealData['name'] as String,
        mealType: MealType.meal, // Default to 'meal' for manual entries
        photoUrl: 'https://via.placeholder.com/150?text=Manual+Entry', // Placeholder image
        photoStoragePath: 'manual_entries/$userId/$mealId.png',
        capturedAt: now,
        loggedDate: DateFormat('yyyy-MM-dd').format(now),
        estimatedCalories: mealData['calories'] as double,
        estimatedProteinG: mealData['protein'] as double,
        estimatedCarbsG: mealData['carbs'] as double,
        estimatedFatG: mealData['fat'] as double,
        analysisStatus: AnalysisStatus.completed, // Manual entries are always completed
        createdAt: now,
        updatedAt: now);

      await _dataService.create('meal_logs', onPressed: () => newMeal.toJson(), docId: mealId);
      _todaysMeals.insert(0, newMeal);
    } catch (e) {
      _error = e.toString();
      debugPrint('Error adding manual meal: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateMealLog(MealLog updatedMeal) async {
    if (!_authController.isSignedIn) {
      _error = 'User not signed in.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _dataService.update('meal_logs', updatedMeal.id, updatedMeal.toJson());
      final index = _todaysMeals.indexWhere((meal) => meal.id == updatedMeal.id);
      if (index != -1) {
        _todaysMeals[index] = updatedMeal;
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('Error updating meal log: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteMealLog(String mealId) async {
    if (!_authController.isSignedIn) {
      _error = 'User not signed in.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _dataService.delete('meal_logs', mealId);
      _todaysMeals.removeWhere((meal) => meal.id == mealId);
    } catch (e) {
      _error = e.toString();
      debugPrint('Error deleting meal log: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

String _nvGeneratedId() => '${DateTime.now().microsecondsSinceEpoch}-${identityHashCode(Object())}';
