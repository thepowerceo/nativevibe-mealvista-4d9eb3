import 'package:flutter/foundation.dart'; // For @immutable
import 'package:collection/collection.dart'; // For DeepCollectionEquality

// ARCHITECTURE: Enum for different meal types for better categorization.
enum MealType {
  breakfast,
  lunch,
  dinner,
  snack,
  other,
}

// ARCHITECTURE: Data model for a single meal entry, including photo and calorie data.
@immutable
class MealEntry {
  final String id;
  final String userId;
  final String? imageUrl;
  final MealType mealType;
  final String description;
  final double calories;
  final double? protein;
  final double? carbs;
  final double? fat;
  final DateTime timestamp;
  final Map<String, dynamic>? aiAnalysisResult;
  final bool isManualEntry;

  const MealEntry({
    required this.id,
    required this.userId,
    this.imageUrl,
    required this.mealType,
    required this.description,
    required this.calories,
    this.protein,
    this.carbs,
    this.fat,
    required this.timestamp,
    this.aiAnalysisResult,
    this.isManualEntry = false,
  });

  // ARCHITECTURE: Factory constructor to create a MealEntry from a JSON map.
  factory MealEntry.fromJson(Map<String, dynamic> json) {
    return MealEntry(
      id: json['id'] as String,
      userId: json['userId'] as String,
      imageUrl: json['imageUrl'] as String?,
      mealType: MealType.values.firstWhere(
        (e) => e.toString().split('.').last == json['mealType'],
        orElse: () => MealType.other,
      ),
      description: json['description'] as String,
      calories: (json['calories'] as num).toDouble(),
      protein: (json['protein'] as num?)?.toDouble(),
      carbs: (json['carbs'] as num?)?.toDouble(),
      fat: (json['fat'] as num?)?.toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      aiAnalysisResult: json['aiAnalysisResult'] is Map<String, dynamic>
          ? json['aiAnalysisResult'] as Map<String, dynamic>
          : null,
      isManualEntry: json['isManualEntry'] as bool? ?? false,
    );
  }

  // ARCHITECTURE: Method to convert a MealEntry object to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'imageUrl': imageUrl,
      'mealType': mealType.toString().split('.').last,
      'description': description,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'timestamp': timestamp.toIso8601String(),
      'aiAnalysisResult': aiAnalysisResult,
      'isManualEntry': isManualEntry,
    };
  }

  // ARCHITECTURE: Method to create a copy of MealEntry with updated fields.
  MealEntry copyWith({
    String? id,
    String? userId,
    String? imageUrl,
    MealType? mealType,
    String? description,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    DateTime? timestamp,
    Map<String, dynamic>? aiAnalysisResult,
    bool? isManualEntry,
  }) {
    return MealEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      imageUrl: imageUrl ?? this.imageUrl,
      mealType: mealType ?? this.mealType,
      description: description ?? this.description,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      timestamp: timestamp ?? this.timestamp,
      aiAnalysisResult: aiAnalysisResult ?? this.aiAnalysisResult,
      isManualEntry: isManualEntry ?? this.isManualEntry,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealEntry &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          imageUrl == other.imageUrl &&
          mealType == other.mealType &&
          description == other.description &&
          calories == other.calories &&
          protein == other.protein &&
          carbs == other.carbs &&
          fat == other.fat &&
          timestamp == other.timestamp &&
          const DeepCollectionEquality().equals(aiAnalysisResult, other.aiAnalysisResult) && // Use DeepCollectionEquality for deep comparison
          isManualEntry == other.isManualEntry);

  @override
  int get hashCode =>
      id.hashCode ^
      userId.hashCode ^
      imageUrl.hashCode ^
      mealType.hashCode ^
      description.hashCode ^
      calories.hashCode ^
      protein.hashCode ^
      carbs.hashCode ^
      fat.hashCode ^
      timestamp.hashCode ^
      const DeepCollectionEquality().hash(aiAnalysisResult) ^ // Use DeepCollectionEquality for deep hash
      isManualEntry.hashCode;
}