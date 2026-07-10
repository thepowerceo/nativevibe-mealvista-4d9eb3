import 'package:flutter/foundation.dart';

@immutable
class IdentifiedFoodItem {
  final String name;
  final int estimatedCalories;
  final double? estimatedProteinG;
  final double? estimatedCarbsG;
  final double? estimatedFatG;
  final String? portionText;
  final double? confidence;

  const IdentifiedFoodItem({
    required this.name,
    required this.estimatedCalories,
    this.estimatedProteinG,
    this.estimatedCarbsG,
    this.estimatedFatG,
    this.portionText,
    this.confidence,
  });

  factory IdentifiedFoodItem.fromJson(Map<String, dynamic> json) {
    return IdentifiedFoodItem(
      name: json['name'] as String,
      estimatedCalories: json['estimated_calories'] as int,
      estimatedProteinG: (json['estimated_protein_g'] as num?)?.toDouble(),
      estimatedCarbsG: (json['estimated_carbs_g'] as num?)?.toDouble(),
      estimatedFatG: (json['estimated_fat_g'] as num?)?.toDouble(),
      portionText: json['portion_text'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'estimated_calories': estimatedCalories,
      'estimated_protein_g': estimatedProteinG,
      'estimated_carbs_g': estimatedCarbsG,
      'estimated_fat_g': estimatedFatG,
      'portion_text': portionText,
      'confidence': confidence,
    };
  }

  IdentifiedFoodItem copyWith({
    String? name,
    int? estimatedCalories,
    double? estimatedProteinG,
    double? estimatedCarbsG,
    double? estimatedFatG,
    double? estimatedFiberG,
    String? portionText,
    double? confidence,
  }) {
    return IdentifiedFoodItem(
      name: name ?? this.name,
      estimatedCalories: estimatedCalories ?? this.estimatedCalories,
      estimatedProteinG: estimatedProteinG ?? this.estimatedProteinG,
      estimatedCarbsG: estimatedCarbsG ?? this.estimatedCarbsG,
      estimatedFatG: estimatedFatG ?? this.estimatedFatG,
      portionText: portionText ?? this.portionText,
      confidence: confidence ?? this.confidence,
    );
  }
}