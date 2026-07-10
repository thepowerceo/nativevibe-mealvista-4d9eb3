import 'package:flutter/foundation.dart';

@immutable
class MealLog {
  final String id;
  final String userId;
  final String mealName;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final String? imageUrl; // Optional, if from camera
  final DateTime timestamp;

  const MealLog({
    required this.id,
    required this.userId,
    required this.mealName,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.imageUrl,
    required this.timestamp,
  });

  factory MealLog.fromJson(Map<String, dynamic> json) {
    return MealLog(
      id: json['id'] as String,
      userId: json['owner_uid'] as String, // Assuming 'owner_uid' from NVDataService
      mealName: json['mealName'] as String,
      calories: json['calories'] as int,
      protein: (json['protein'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      fat: (json['fat'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String?,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_uid': userId,
      'mealName': mealName,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'imageUrl': imageUrl,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  MealLog copyWith({
    String? id,
    String? userId,
    String? mealName,
    int? calories,
    double? protein,
    double? carbs,
    double? fat,
    String? imageUrl,
    DateTime? timestamp,
  }) {
    return MealLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      mealName: mealName ?? this.mealName,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      imageUrl: imageUrl ?? this.imageUrl,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}