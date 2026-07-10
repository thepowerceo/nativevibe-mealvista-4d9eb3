import 'package:flutter/material.dart';
import 'package:macro_muse/models/meal_entry.dart';
import 'package:macro_muse/services/nv_auth_service.dart';
import 'package:macro_muse/services/nv_data_service.dart';
class MealProvider extends ChangeNotifier {
  final NVDataService _dataService;
  final NVAuthService _authService;
  List<MealEntry> _todayMeals = [];
  bool _isLoading = false;
  String? _error;

  List<MealEntry> get todayMeals => _todayMeals;
  bool get isLoading => _isLoading;
  String? get error => _error;

  MealProvider(this._dataService, this._authService);

  Future<void> fetchMealsForToday() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (!_authService.isSignedIn || _authService.currentUser == null) {
        throw Exception('User not signed in.');
      }
      final String ownerUid = _authService.currentUser!['id'] as String;
      final String today = DateTime.now().toIso8601String().substring(0, 10);

      // ARCHITECTURE: NVDataService does not support complex queries like 'where logged_date = today'
      // We fetch all and filter client-side for now. Future work: add server-side filtering.
      final List<Map<String, dynamic>> rawMeals = await _dataService.list('meal_logs');
      _todayMeals = rawMeals
          .map((json) => MealEntry.fromJson(json))
          .where((meal) => meal.ownerUid == ownerUid && meal.loggedDate == today)
          .toList();
      _todayMeals.sort((a, b) => b.capturedAt.compareTo(a.capturedAt)); // Newest first
    } catch (e) {
      _error = e.toString();
      debugPrint('Error fetching meals: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMeal(Map<String, dynamic> mealData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (!_authService.isSignedIn || _authService.currentUser == null) {
        throw Exception('User not signed in.');
      }
      final String ownerUid = _authService.currentUser!['id'] as String;
      final String profileId = ownerUid; // Assuming profileId is same as ownerUid
      final String mealId = _nvGeneratedId();
      final String loggedDate = DateTime.now().toIso8601String().substring(0, 10);

      final Map<String, dynamic> newMealLog = {
        'id': mealId,
        'owner_uid': ownerUid,
        'profile_id': profileId,
        'logged_date': loggedDate,
        'is_favorite': false,
        ...mealData,
      };

      await _dataService.create('meal_logs', newMealLog, docId: mealId);
      await fetchMealsForToday(); // Refresh the list
    } catch (e) {
      _error = e.toString();
      debugPrint('Error adding meal: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  MealEntry? getMealById(String id) {
    try {
      return _todayMeals.firstWhere((meal) => meal.id == id);
    } catch (e) {
      return null;
    }
  }

  // FUTURE_WORK: Implement update and delete meal functionality
}

String _nvGeneratedId() => '${DateTime.now().microsecondsSinceEpoch}-${identityHashCode(Object())}';
