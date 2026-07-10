import 'package:flutter/material.dart';
import 'package:meal_vista/models/meal_log.dart';
import 'package:meal_vista/services/api_service.dart';
import 'package:meal_vista/providers/auth_controller.dart';
import 'package:provider/provider.dart';

class MealProvider with ChangeNotifier {
  final AuthController _auth;
  final ApiService _api;

  List<MealLog> _meals = [];
  bool _isLoading = false;
  String? _errorMessage;

  MealProvider(this._auth, this._api) {
    _auth.addListener(_onAuthChange);
    if (_auth.isSignedIn) {
      fetchMeals();
    }
  }

  void updateAuth(AuthController newAuth) {
    // No need to remove/add listener if AuthController instance is stable
    // and only its internal state changes.
    // If AuthController instance itself changes, ProxyProvider will handle it.
  }

  void _onAuthChange() {
    if (_auth.isSignedIn) {
      fetchMeals();
    } else {
      _meals = [];
      notifyListeners();
    }
  }

  List<MealLog> get meals => _meals;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchMeals() async {
    if (!_auth.isSignedIn) {
      _meals = [];
      notifyListeners();
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetchedMeals = await _api.dataService.list('meals');
      _meals = fetchedMeals.map((json) => MealLog.fromJson(json)).toList();
      _meals.sort((a, b) => b.timestamp.compareTo(a.timestamp)); // Sort by newest first
    } catch (e) {
      _errorMessage = 'Failed to fetch meals: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMeal(MealLog meal) async {
    if (!_auth.isSignedIn) {
      _errorMessage = 'Not signed in to add meal.';
      notifyListeners();
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // The NVDataService.create method automatically adds owner_uid.
      // We pass the meal data, and the service handles the rest.
      final newMealData = await _api.dataService.create('meals', meal.toJson());
      final newMeal = MealLog.fromJson(newMealData);
      _meals.insert(0, newMeal); // Add to the beginning
    } catch (e) {
      _errorMessage = 'Failed to add meal: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // New method for history screen
  Map<DateTime, List<MealLog>> get mealsGroupedByDate {
    if (_meals.isEmpty) return {};

    final Map<DateTime, List<MealLog>> grouped = {};
    for (var meal in _meals) {
      final date = DateTime(meal.timestamp.year, meal.timestamp.month, meal.timestamp.day);
      grouped.putIfAbsent(date, () => []).add(meal);
    }

    // Sort meals within each group by timestamp (newest first)
    grouped.forEach((key, value) {
      value.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    });

    // Sort the dates themselves (newest date first)
    final sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return { for (var date in sortedDates) date : grouped[date]! };
  }

  // New method for dashboard screen
  Map<String, double> getDailyNutritionSummary(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final mealsForDay = _meals.where((meal) =>
        meal.timestamp.isAfter(startOfDay.subtract(const Duration(milliseconds: 1))) && // Inclusive start
        meal.timestamp.isBefore(endOfDay.add(const Duration(milliseconds: 1))) // Inclusive end
    ).toList();

    double totalCalories = 0;
    double totalProtein = 0;
    double totalCarbs = 0;
    double totalFat = 0;

    for (var meal in mealsForDay) {
      totalCalories += meal.calories;
      totalProtein += meal.protein;
      totalCarbs += meal.carbs;
      totalFat += meal.fat;
    }

    return {
      'calories': totalCalories,
      'protein': totalProtein,
      'carbs': totalCarbs,
      'fat': totalFat,
    };
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChange);
    super.dispose();
  }
}