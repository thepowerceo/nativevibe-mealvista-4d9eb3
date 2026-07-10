import 'package:flutter/foundation.dart';
import 'package:meal_mirror/models/identified_food_item.dart'; // New import

@immutable
class MealLog {
  final String id;
  final String ownerUid; // Renamed from userId to match data contract
  final String profileId;
  final String mealName;
  final String mealType;
  final String photoUrl; // Required as per data contract
  final String photoStoragePath; // Required as per data contract
  final DateTime capturedAt;
  final String loggedDate; // YYYY-MM-DD format
  final int estimatedCalories;
  final double? estimatedProteinG;
  final double? estimatedCarbsG;
  final double? estimatedFatG;
  final double? estimatedFiberG;
  final String? servingSizeText;
  final String? aiSummary;
  final double? aiConfidence;
  final String? aiModelSource;
  final List<IdentifiedFoodItem> identifiedItems;
  final String? userNotes;
  final bool isFavorite;
  final String analysisStatus; // pending_upload, analyzing, completed, failed, edited
  final String? lastErrorMessage;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MealLog({
    required this.id,
    required this.ownerUid,
    required this.profileId,
    required this.mealName,
    required this.mealType,
    required this.photoUrl,
    required this.photoStoragePath,
    required this.capturedAt,
    required this.loggedDate,
    required this.estimatedCalories,
    this.estimatedProteinG,
    this.estimatedCarbsG,
    this.estimatedFatG,
    this.estimatedFiberG,
    this.servingSizeText,
    this.aiSummary,
    this.aiConfidence,
    this.aiModelSource,
    this.identifiedItems = const [],
    this.userNotes,
    this.isFavorite = false,
    this.analysisStatus = 'pending_upload',
    this.lastErrorMessage,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MealLog.fromJson(Map<String, dynamic> json) {
    return MealLog(
      id: json['id'] as String,
      ownerUid: json['owner_uid'] as String,
      profileId: json['profile_id'] as String,
      mealName: json['meal_name'] as String,
      mealType: json['meal_type'] as String,
      photoUrl: json['photo_url'] as String,
      photoStoragePath: json['photo_storage_path'] as String,
      capturedAt: DateTime.parse(json['captured_at'] as String),
      loggedDate: json['logged_date'] as String,
      estimatedCalories: json['estimated_calories'] as int,
      estimatedProteinG: (json['estimated_protein_g'] as num?)?.toDouble(),
      estimatedCarbsG: (json['estimated_carbs_g'] as num?)?.toDouble(),
      estimatedFatG: (json['estimated_fat_g'] as num?)?.toDouble(),
      estimatedFiberG: (json['estimated_fiber_g'] as num?)?.toDouble(),
      servingSizeText: json['serving_size_text'] as String?,
      aiSummary: json['ai_summary'] as String?,
      aiConfidence: (json['ai_confidence'] as num?)?.toDouble(),
      aiModelSource: json['ai_model_source'] as String?,
      identifiedItems: (json['identified_items'] as List<dynamic>?)
              ?.map((e) => IdentifiedFoodItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      userNotes: json['user_notes'] as String?,
      isFavorite: json['is_favorite'] as bool? ?? false,
      analysisStatus: json['analysis_status'] as String? ?? 'completed',
      lastErrorMessage: json['last_error_message'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_uid': ownerUid,
      'profile_id': profileId,
      'meal_name': mealName,
      'meal_type': mealType,
      'photo_url': photoUrl,
      'photo_storage_path': photoStoragePath,
      'captured_at': capturedAt.toIso8601String(),
      'logged_date': loggedDate,
      'estimated_calories': estimatedCalories,
      'estimated_protein_g': estimatedProteinG,
      'estimated_carbs_g': estimatedCarbsG,
      'estimated_fat_g': estimatedFatG,
      'estimated_fiber_g': estimatedFiberG,
      'serving_size_text': servingSizeText,
      'ai_summary': aiSummary,
      'ai_confidence': aiConfidence,
      'ai_model_source': aiModelSource,
      'identified_items': identifiedItems.map((e) => e.toJson()).toList(),
      'user_notes': userNotes,
      'is_favorite': isFavorite,
      'analysis_status': analysisStatus,
      'last_error_message': lastErrorMessage,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  MealLog copyWith({
    String? id,
    String? ownerUid,
    String? profileId,
    String? mealName,
    String? mealType,
    String? photoUrl,
    String? photoStoragePath,
    DateTime? capturedAt,
    String? loggedDate,
    int? estimatedCalories,
    double? estimatedProteinG,
    double? estimatedCarbsG,
    double? estimatedFatG,
    double? estimatedFiberG,
    String? servingSizeText,
    String? aiSummary,
    double? aiConfidence,
    String? aiModelSource,
    List<IdentifiedFoodItem>? identifiedItems,
    String? userNotes,
    bool? isFavorite,
    String? analysisStatus,
    String? lastErrorMessage,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MealLog(
      id: id ?? this.id,
      ownerUid: ownerUid ?? this.ownerUid,
      profileId: profileId ?? this.profileId,
      mealName: mealName ?? this.mealName,
      mealType: mealType ?? this.mealType,
      photoUrl: photoUrl ?? this.photoUrl,
      photoStoragePath: photoStoragePath ?? this.photoStoragePath,
      capturedAt: capturedAt ?? this.capturedAt,
      loggedDate: loggedDate ?? this.loggedDate,
      estimatedCalories: estimatedCalories ?? this.estimatedCalories,
      estimatedProteinG: estimatedProteinG ?? this.estimatedProteinG,
      estimatedCarbsG: estimatedCarbsG ?? this.estimatedCarbsG,
      estimatedFatG: estimatedFatG ?? this.estimatedFatG,
      estimatedFiberG: estimatedFiberG ?? this.estimatedFiberG,
      servingSizeText: servingSizeText ?? this.servingSizeText,
      aiSummary: aiSummary ?? this.aiSummary,
      aiConfidence: aiConfidence ?? this.aiConfidence,
      aiModelSource: aiModelSource ?? this.aiModelSource,
      identifiedItems: identifiedItems ?? this.identifiedItems,
      userNotes: userNotes ?? this.userNotes,
      isFavorite: isFavorite ?? this.isFavorite,
      analysisStatus: analysisStatus ?? this.analysisStatus,
      lastErrorMessage: lastErrorMessage ?? this.lastErrorMessage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}