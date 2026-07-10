import 'package:macro_muse/models/meal_entry.dart';

// This file is deprecated and replaced by meal_entry.dart
// It is kept for reference during the transition.

enum AnalysisStatus {
  processing,
  failed,
  completed,
}

class MealLog {
  final String id;
  final String mealName;
  final MealType mealType;
  final String photoUrl;
  final DateTime createdAt;
  final int estimatedCalories;
  final AnalysisStatus analysisStatus;
  final String? lastErrorMessage;

  MealLog({
    required this.id,
    required this.mealName,
    required this.mealType,
    required this.photoUrl,
    required this.createdAt,
    required this.estimatedCalories,
    this.analysisStatus = AnalysisStatus.completed,
    this.lastErrorMessage,
  });

  factory MealLog.fromJson(Map<String, dynamic> json) {
    return MealLog(
      id: json['id'] as String,
      mealName: json['meal_name'] as String,
      mealType: MealType.values.firstWhere(
          (e) => e.toString().split('.').last == json['meal_type'],
          orElse: () => MealType.meal),
      photoUrl: json['photo_url'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      estimatedCalories: json['estimated_calories'] as int,
      analysisStatus: AnalysisStatus.values.firstWhere(
          (e) => e.toString().split('.').last == json['analysis_status'],
          orElse: () => AnalysisStatus.completed),
      lastErrorMessage: json['last_error_message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'meal_name': mealName,
      'meal_type': mealType.toString().split('.').last,
      'photo_url': photoUrl,
      'created_at': createdAt.toIso8601String(),
      'estimated_calories': estimatedCalories,
      'analysis_status': analysisStatus.toString().split('.').last,
      'last_error_message': lastErrorMessage,
    };
  }
}