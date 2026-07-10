import 'package:flutter/material.dart';

import 'package:flutter/foundation.dart';
// ARCHITECTURE: Enum for meal analysis status
enum AnalysisStatus {
  pendingUpload, // Initial state after photo capture, before upload
  analyzing, // Photo uploaded, AI analysis in progress
  completed, // AI analysis successful
  failed, // AI analysis failed
  edited, // User manually edited the meal details after AI analysis
}

// ARCHITECTURE: Enum for meal type
enum MealType {
  breakfast,
  lunch,
  dinner,
  snack,
  meal,
}

@immutable
class MealLog {
  final String id;
  final String ownerUid;
  final String profileId;
  final String mealName;
  final MealType mealType;
  final String photoUrl;
  final String photoStoragePath;
  final DateTime capturedAt;
  final String loggedDate; // YYYY-MM-DD
  final double estimatedCalories;
  final double estimatedProteinG;
  final double estimatedCarbsG;
  final double estimatedFatG;
  final double estimatedFiberG;
  final String? servingSizeText;
  final String? aiSummary;
  final double? aiConfidence;
  final String? aiModelSource;
  final List<IdentifiedItem> identifiedItems;
  final String? userNotes;
  final bool isFavorite;
  final AnalysisStatus analysisStatus;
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
    this.estimatedProteinG = 0.0,
    this.estimatedCarbsG = 0.0,
    this.estimatedFatG = 0.0,
    this.estimatedFiberG = 0.0,
    this.servingSizeText,
    this.aiSummary,
    this.aiConfidence,
    this.aiModelSource,
    this.identifiedItems = const [],
    this.userNotes,
    this.isFavorite = false,
    this.analysisStatus = AnalysisStatus.completed,
    this.lastErrorMessage,
    required this.createdAt,
    required this.updatedAt,
  });

  // ARCHITECTURE: Factory constructor to create a MealLog from a JSON map
  factory MealLog.fromJson(Map<String, dynamic> json) {
    return MealLog(
      id: json['id'] as String,
      ownerUid: json['owner_uid'] as String,
      profileId: json['profile_id'] as String,
      mealName: json['meal_name'] as String,
      mealType: MealType.values.firstWhere(
          (e) => e.toString() == 'MealType.${json['meal_type']}',
          orElse: () => MealType.meal),
      photoUrl: json['photo_url'] as String,
      photoStoragePath: json['photo_storage_path'] as String,
      capturedAt: DateTime.parse(json['captured_at'] as String),
      loggedDate: json['logged_date'] as String,
      estimatedCalories: (json['estimated_calories'] as num).toDouble(),
      estimatedProteinG: (json['estimated_protein_g'] as num?)?.toDouble() ?? 0.0,
      estimatedCarbsG: (json['estimated_carbs_g'] as num?)?.toDouble() ?? 0.0,
      estimatedFatG: (json['estimated_fat_g'] as num?)?.toDouble() ?? 0.0,
      estimatedFiberG: (json['estimated_fiber_g'] as num?)?.toDouble() ?? 0.0,
      servingSizeText: json['serving_size_text'] as String?,
      aiSummary: json['ai_summary'] as String?,
      aiConfidence: (json['ai_confidence'] as num?)?.toDouble(),
      aiModelSource: json['ai_model_source'] as String?,
      identifiedItems: (json['identified_items'] as List<dynamic>?)
              ?.map((e) => IdentifiedItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      userNotes: json['user_notes'] as String?,
      isFavorite: json['is_favorite'] as bool,
      analysisStatus: AnalysisStatus.values.firstWhere(
          (e) => e.toString() == 'AnalysisStatus.${json['analysis_status']}',
          orElse: () => AnalysisStatus.completed),
      lastErrorMessage: json['last_error_message'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String));
  }

  // ARCHITECTURE: Method to convert a MealLog to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_uid': ownerUid,
      'profile_id': profileId,
      'meal_name': mealName,
      'meal_type': mealType.toString().split('.').last,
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
      'analysis_status': analysisStatus.toString().split('.').last,
      'last_error_message': lastErrorMessage,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // ARCHITECTURE: Method to create a copy of MealLog with updated fields
  MealLog copyWith({
    String? id,
    String? ownerUid,
    String? profileId,
    String? mealName,
    MealType? mealType,
    String? photoUrl,
    String? photoStoragePath,
    DateTime? capturedAt,
    String? loggedDate,
    double? estimatedCalories,
    double? estimatedProteinG,
    double? estimatedCarbsG,
    double? estimatedFatG,
    double? estimatedFiberG,
    String? servingSizeText,
    String? aiSummary,
    double? aiConfidence,
    String? aiModelSource,
    List<IdentifiedItem>? identifiedItems,
    String? userNotes,
    bool? isFavorite,
    AnalysisStatus? analysisStatus,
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
      updatedAt: updatedAt ?? this.updatedAt);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealLog &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          ownerUid == other.ownerUid &&
          profileId == other.profileId &&
          mealName == other.mealName &&
          mealType == other.mealType &&
          photoUrl == other.photoUrl &&
          photoStoragePath == other.photoStoragePath &&
          capturedAt == other.capturedAt &&
          loggedDate == other.loggedDate &&
          estimatedCalories == other.estimatedCalories &&
          estimatedProteinG == other.estimatedProteinG &&
          estimatedCarbsG == other.estimatedCarbsG &&
          estimatedFatG == other.estimatedFatG &&
          estimatedFiberG == other.estimatedFiberG &&
          servingSizeText == other.servingSizeText &&
          aiSummary == other.aiSummary &&
          aiConfidence == other.aiConfidence &&
          aiModelSource == other.aiModelSource &&
          listEquals(identifiedItems, other.identifiedItems) && // Deep comparison for list
          userNotes == other.userNotes &&
          isFavorite == other.isFavorite &&
          analysisStatus == other.analysisStatus &&
          lastErrorMessage == other.lastErrorMessage &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      ownerUid.hashCode ^
      profileId.hashCode ^
      mealName.hashCode ^
      mealType.hashCode ^
      photoUrl.hashCode ^
      photoStoragePath.hashCode ^
      capturedAt.hashCode ^
      loggedDate.hashCode ^
      estimatedCalories.hashCode ^
      estimatedProteinG.hashCode ^
      estimatedCarbsG.hashCode ^
      estimatedFatG.hashCode ^
      estimatedFiberG.hashCode ^
      servingSizeText.hashCode ^
      aiSummary.hashCode ^
      aiConfidence.hashCode ^
      aiModelSource.hashCode ^
      identifiedItems.hashCode ^
      userNotes.hashCode ^
      isFavorite.hashCode ^
      analysisStatus.hashCode ^
      lastErrorMessage.hashCode ^
      createdAt.hashCode ^
      updatedAt.hashCode;
}

@immutable
class IdentifiedItem {
  final String name;
  final double estimatedCalories;
  final double estimatedProteinG;
  final double estimatedCarbsG;
  final double estimatedFatG;
  final String? portionText;
  final double? confidence;

  const IdentifiedItem({
    required this.name,
    required this.estimatedCalories,
    this.estimatedProteinG = 0.0,
    this.estimatedCarbsG = 0.0,
    this.estimatedFatG = 0.0,
    this.portionText,
    this.confidence,
  });

  factory IdentifiedItem.fromJson(Map<String, dynamic> json) {
    return IdentifiedItem(
      name: json['name'] as String,
      estimatedCalories: (json['estimated_calories'] as num).toDouble(),
      estimatedProteinG: (json['estimated_protein_g'] as num?)?.toDouble() ?? 0.0,
      estimatedCarbsG: (json['estimated_carbs_g'] as num?)?.toDouble() ?? 0.0,
      estimatedFatG: (json['estimated_fat_g'] as num?)?.toDouble() ?? 0.0,
      portionText: json['portion_text'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble());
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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IdentifiedItem &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          estimatedCalories == other.estimatedCalories &&
          estimatedProteinG == other.estimatedProteinG &&
          estimatedCarbsG == other.estimatedCarbsG &&
          estimatedFatG == other.estimatedFatG &&
          portionText == other.portionText &&
          confidence == other.confidence;

  @override
  int get hashCode =>
      name.hashCode ^
      estimatedCalories.hashCode ^
      estimatedProteinG.hashCode ^
      estimatedCarbsG.hashCode ^
      estimatedFatG.hashCode ^
      portionText.hashCode ^
      confidence.hashCode;
}