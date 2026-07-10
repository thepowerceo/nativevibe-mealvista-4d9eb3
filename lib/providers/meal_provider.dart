import 'package:flutter/material.dart';
import 'package:meal_mirror/models/meal_log.dart';
import 'package:meal_mirror/services/nv_data_service.dart';
import 'package:meal_mirror/providers/auth_controller.dart'; // Import AuthController

// ARCHITECTURE: Provider for managing meal logs.
class MealProvider extends ChangeNotifier {
  final NVDataService _dataService;
  final AuthController _authController; // Dependency on AuthController

  List<MealLog> _meals = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<MealLog> get meals => _meals;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  MealProvider(this._dataService, this._authController) {
    _authController.addListener(_onAuthChange);
    _loadMeals(); // Load meals initially
  }

  @override
  void dispose() {
    _authController.removeListener(_onAuthChange);
    super.dispose();
  }

  void _onAuthChange() {
    // Reload meals when auth state changes (e.g., user signs in/out)
    _meals = []; // Clear existing meals
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    if (!_authController.isSignedIn) {
      _meals = [];
      _errorMessage = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String? userId = _authController.currentUser?['id'] as String?;
      if (userId == null) {
        throw Exception('User ID not available for loading meals.');
      }

      // USER_DECISION: Fetch meals for the current user.
      final List<Map<String, dynamic>> mealData = await _dataService.list(
        collection: 'meal_logs',
        ownerUid: userId,
      );
      _meals = mealData.map((json) => MealLog.fromJson(json)).toList();
      _meals.sort((a, b) => b.capturedAt.compareTo(a.capturedAt)); // Sort by most recent
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error loading meals: $_errorMessage');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMeal(MealLog meal) async {
    if (!_authController.isSignedIn || _authController.currentUser == null) {
      _errorMessage = 'User not signed in.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String? userId = _authController.currentUser!['id'] as String?;
      if (userId == null) {
        throw Exception('User ID not available for adding meal.');
      }

      // Ensure ownerUid and profileId are correctly set
      final mealToSave = meal.copyWith(
        ownerUid: userId,
        profileId: userId,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // USER_DECISION: Add meal to 'meal_logs' collection.
      final Map<String, dynamic> newMealData = await _dataService.create(
        collection: 'meal_logs',
        documentId: mealToSave.id,
        data: mealToSave.toJson(),
      );

      _meals.insert(0, MealLog.fromJson(newMealData)); // Add to the beginning
      _meals.sort((a, b) => b.capturedAt.compareTo(a.capturedAt)); // Re-sort
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error adding meal: $_errorMessage');
      rethrow; // Rethrow to be caught by UI
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateMeal(MealLog meal) async {
    if (!_authController.isSignedIn || _authController.currentUser == null) {
      _errorMessage = 'User not signed in.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String? userId = _authController.currentUser!['id'] as String?;
      if (userId == null) {
        throw Exception('User ID not available for updating meal.');
      }

      final mealToUpdate = meal.copyWith(updatedAt: DateTime.now());

      // USER_DECISION: Update meal in 'meal_logs' collection.
      await _dataService.update(
        collection: 'meal_logs',
        documentId: mealToUpdate.id,
        data: mealToUpdate.toJson(),
      );

      final index = _meals.indexWhere((m) => m.id == mealToUpdate.id);
      if (index != -1) {
        _meals[index] = mealToUpdate;
        _meals.sort((a, b) => b.capturedAt.compareTo(a.capturedAt)); // Re-sort
      }
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error updating meal: $_errorMessage');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteMeal(String mealId) async {
    if (!_authController.isSignedIn || _authController.currentUser == null) {
      _errorMessage = 'User not signed in.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String? userId = _authController.currentUser!['id'] as String?;
      if (userId == null) {
        throw Exception('User ID not available for deleting meal.');
      }

      // USER_DECISION: Delete meal from 'meal_logs' collection.
      await _dataService.delete(
        collection: 'meal_logs',
        documentId: mealId,
        ownerUid: userId,
      );

      _meals.removeWhere((meal) => meal.id == mealId);
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error deleting meal: $_errorMessage');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}