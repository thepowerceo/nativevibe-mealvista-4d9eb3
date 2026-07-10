import 'package:flutter/foundation.dart';

@immutable
class UserProfile {
  final String id;
  final String ownerUid;
  final String? email;
  final String displayName;
  final String? avatarUrl;
  final double dailyCalorieGoal;
  final double proteinGoalG;
  final double carbGoalG;
  final double fatGoalG;
  final String preferredUnits;
  final String activityLevel;
  final bool onboardingCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.id,
    required this.ownerUid,
    this.email,
    required this.displayName,
    this.avatarUrl,
    required this.dailyCalorieGoal,
    required this.proteinGoalG,
    required this.carbGoalG,
    required this.fatGoalG,
    required this.preferredUnits,
    required this.activityLevel,
    required this.onboardingCompleted,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      ownerUid: json['owner_uid'] as String,
      email: json['email'] as String?,
      displayName: json['display_name'] as String,
      avatarUrl: json['avatar_url'] as String?,
      dailyCalorieGoal: (json['daily_calorie_goal'] as num).toDouble(),
      proteinGoalG: (json['protein_goal_g'] as num).toDouble(),
      carbGoalG: (json['carb_goal_g'] as num).toDouble(),
      fatGoalG: (json['fat_goal_g'] as num).toDouble(),
      preferredUnits: json['preferred_units'] as String,
      activityLevel: json['activity_level'] as String,
      onboardingCompleted: json['onboarding_completed'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_uid': ownerUid,
      'email': email,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'daily_calorie_goal': dailyCalorieGoal,
      'protein_goal_g': proteinGoalG,
      'carb_goal_g': carbGoalG,
      'fat_goal_g': fatGoalG,
      'preferred_units': preferredUnits,
      'activity_level': activityLevel,
      'onboarding_completed': onboardingCompleted,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? id,
    String? ownerUid,
    String? email,
    String? displayName,
    String? avatarUrl,
    double? dailyCalorieGoal,
    double? proteinGoalG,
    double? carbGoalG,
    double? fatGoalG,
    String? preferredUnits,
    String? activityLevel,
    bool? onboardingCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      ownerUid: ownerUid ?? this.ownerUid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
      proteinGoalG: proteinGoalG ?? this.proteinGoalG,
      carbGoalG: carbGoalG ?? this.carbGoalG,
      fatGoalG: fatGoalG ?? this.fatGoalG,
      preferredUnits: preferredUnits ?? this.preferredUnits,
      activityLevel: activityLevel ?? this.activityLevel,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          ownerUid == other.ownerUid &&
          email == other.email &&
          displayName == other.displayName &&
          avatarUrl == other.avatarUrl &&
          dailyCalorieGoal == other.dailyCalorieGoal &&
          proteinGoalG == other.proteinGoalG &&
          carbGoalG == other.carbGoalG &&
          fatGoalG == other.fatGoalG &&
          preferredUnits == other.preferredUnits &&
          activityLevel == other.activityLevel &&
          onboardingCompleted == other.onboardingCompleted &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      ownerUid.hashCode ^
      email.hashCode ^
      displayName.hashCode ^
      avatarUrl.hashCode ^
      dailyCalorieGoal.hashCode ^
      proteinGoalG.hashCode ^
      carbGoalG.hashCode ^
      fatGoalG.hashCode ^
      preferredUnits.hashCode ^
      activityLevel.hashCode ^
      onboardingCompleted.hashCode ^
      createdAt.hashCode ^
      updatedAt.hashCode;
}