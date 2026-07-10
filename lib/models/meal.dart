import 'package:flutter/foundation.dart';
import 'package:collection/collection.dart'; // For sum extension

@immutable
class Meal {
  final String id;
  final String name;
  final int calories;
  final DateTime date; // Timestamp for the meal
  final String? imageUrl; // Optional, for photo-captured meals

  const Meal({
    required this.id,
    required this.name,
    required this.calories,
    required this.date,
    this.imageUrl,
  });

  Meal copyWith({
    String? id,
    String? name,
    int? calories,
    DateTime? date,
    String? imageUrl,
  }) {
    return Meal(
      id: id ?? this.id,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      date: date ?? this.date,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  // ARCHITECTURE: Add serialization for Meal model.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'calories': calories,
      'date': date.toIso8601String(),
      'imageUrl': imageUrl,
    };
  }

  // ARCHITECTURE: Add deserialization for Meal model.
  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['id'] as String,
      name: json['name'] as String,
      calories: json['calories'] as int,
      date: DateTime.parse(json['date'] as String),
      imageUrl: json['imageUrl'] as String?,
    );
  }
}

@immutable
class DailyLog {
  final DateTime date;
  final List<Meal> meals;

  const DailyLog({
    required this.date,
    this.meals = const [],
  });

  // ARCHITECTURE: Calculate total calories on demand for DailyLog.
  int get totalCalories {
    return meals.map((meal) => meal.calories).sum;
  }

  DailyLog copyWith({
    DateTime? date,
    List<Meal>? meals,
  }) {
    return DailyLog(
      date: date ?? this.date,
      meals: meals ?? this.meals,
    );
  }

  // ARCHITECTURE: Add serialization for DailyLog model.
  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'meals': meals.map((meal) => meal.toJson()).toList(),
    };
  }

  // ARCHITECTURE: Add deserialization for DailyLog model.
  factory DailyLog.fromJson(Map<String, dynamic> json) {
    return DailyLog(
      date: DateTime.parse(json['date'] as String),
      meals: (json['meals'] as List<dynamic>)
          .map((e) => Meal.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  // Helper to add a meal to the log, ensuring immutability and sorting.
  DailyLog addMeal(Meal meal) {
    final updatedMeals = List<Meal>.from(meals)..add(meal);
    updatedMeals.sort((a, b) => a.date.compareTo(b.date));
    return copyWith(meals: updatedMeals);
  }

  // Helper to remove a meal from the log, ensuring immutability.
  DailyLog removeMeal(String mealId) {
    final updatedMeals = meals.where((meal) => meal.id != mealId).toList();
    return copyWith(meals: updatedMeals);
  }

  // Helper to update an existing meal, ensuring immutability and sorting.
  DailyLog updateMeal(Meal updatedMeal) {
    final updatedMeals = meals.map((meal) {
      if (meal.id == updatedMeal.id) {
        return updatedMeal;
      }
      return meal;
    }).toList();
    updatedMeals.sort((a, b) => a.date.compareTo(b.date));
    return copyWith(meals: updatedMeals);
  }
}