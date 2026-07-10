import 'package:flutter/foundation.dart';

@immutable
class DailySummary {
  final String? id;
  final String? ownerUid;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String dateKey;
  final num? totalCalories;
  final num? mealCount;
  final String? lastMealEntryId;
  final num? goalCalories;
  final num? remainingCalories;

  const DailySummary({
    this.id,
    this.ownerUid,
    this.createdAt,
    this.updatedAt,
    required this.dateKey,
    this.totalCalories,
    this.mealCount,
    this.lastMealEntryId,
    this.goalCalories,
    this.remainingCalories,
  });

  factory DailySummary.fromJson(Map<String, dynamic> json) {
    return DailySummary(
      id: json['id'] as String?,
      ownerUid: json['owner_uid'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.tryParse(json['updated_at'] as String),
      dateKey: json['date_key'] as String,
      totalCalories: json['total_calories'] as num?,
      mealCount: json['meal_count'] as num?,
      lastMealEntryId: json['last_meal_entry_id'] as String?,
      goalCalories: json['goal_calories'] as num?,
      remainingCalories: json['remaining_calories'] as num?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_uid': ownerUid,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'date_key': dateKey,
      'total_calories': totalCalories,
      'meal_count': mealCount,
      'last_meal_entry_id': lastMealEntryId,
      'goal_calories': goalCalories,
      'remaining_calories': remainingCalories,
    };
  }

  DailySummary copyWith({
    String? id,
    String? ownerUid,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? dateKey,
    num? totalCalories,
    num? mealCount,
    String? lastMealEntryId,
    num? goalCalories,
    num? remainingCalories,
  }) {
    return DailySummary(
      id: id ?? this.id,
      ownerUid: ownerUid ?? this.ownerUid,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dateKey: dateKey ?? this.dateKey,
      totalCalories: totalCalories ?? this.totalCalories,
      mealCount: mealCount ?? this.mealCount,
      lastMealEntryId: lastMealEntryId ?? this.lastMealEntryId,
      goalCalories: goalCalories ?? this.goalCalories,
      remainingCalories: remainingCalories ?? this.remainingCalories,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailySummary &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          ownerUid == other.ownerUid &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          dateKey == other.dateKey &&
          totalCalories == other.totalCalories &&
          mealCount == other.mealCount &&
          lastMealEntryId == other.lastMealEntryId &&
          goalCalories == other.goalCalories &&
          remainingCalories == other.remainingCalories;

  @override
  int get hashCode =>
      id.hashCode ^
      ownerUid.hashCode ^
      createdAt.hashCode ^
      updatedAt.hashCode ^
      dateKey.hashCode ^
      totalCalories.hashCode ^
      mealCount.hashCode ^
      lastMealEntryId.hashCode ^
      goalCalories.hashCode ^
      remainingCalories.hashCode;
}